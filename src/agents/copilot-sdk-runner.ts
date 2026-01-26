/**
 * Copilot SDK Agent Runner
 *
 * Uses GitHub Copilot SDK as the agent backend with native tool execution.
 * The Copilot CLI handles tool execution platform-appropriately (PowerShell on Windows, bash on Unix).
 *
 * Benefits:
 * - Platform-aware tool execution (no "head not found" on Windows)
 * - Uses existing Copilot subscription (no extra API keys needed)
 * - GitHub-native capabilities (repos, PRs, issues awareness)
 * - Built-in permission controls
 */

import type { CopilotClient, CopilotSession, SessionConfig, SessionEvent } from "@github/copilot-sdk";
import type { ClawdbotConfig } from "../config/config.js";
import { createSubsystemLogger } from "../logging/subsystem.js";
import type { EmbeddedPiRunResult, EmbeddedPiRunMeta } from "./pi-embedded-runner/types.js";

const log = createSubsystemLogger("agent/copilot-sdk");

export type CopilotSdkRunnerParams = {
  sessionId: string;
  sessionKey?: string;
  prompt: string;
  model?: string;
  config?: ClawdbotConfig;
  workspaceDir: string;
  extraSystemPrompt?: string;
  timeoutMs?: number;
  streamParams?: {
    onText?: (text: string) => void;
    onToolStart?: (name: string, args: unknown) => void;
    onToolEnd?: (name: string, result: unknown) => void;
  };
};

export type CopilotSdkRunnerResult = EmbeddedPiRunResult;

// Lazy-load the SDK to avoid import errors when not installed
let _CopilotClient: typeof CopilotClient | null = null;

async function getCopilotClient(): Promise<typeof CopilotClient> {
  if (_CopilotClient) return _CopilotClient;
  try {
    const sdk = await import("@github/copilot-sdk");
    _CopilotClient = sdk.CopilotClient;
    return _CopilotClient;
  } catch (error) {
    throw new Error(
      "Copilot SDK not available. Install with: pnpm add @github/copilot-sdk\n" +
      "And ensure Copilot CLI is installed and authenticated: gh auth login",
    );
  }
}

/**
 * Check if Copilot SDK backend is available
 */
export async function isCopilotSdkAvailable(): Promise<boolean> {
  try {
    await getCopilotClient();
    return true;
  } catch {
    return false;
  }
}

/**
 * Get Copilot SDK status for diagnostics
 */
export async function getCopilotSdkStatus(): Promise<{
  available: boolean;
  error?: string;
}> {
  try {
    await getCopilotClient();
    return { available: true };
  } catch (error) {
    return {
      available: false,
      error: error instanceof Error ? error.message : String(error),
    };
  }
}

/**
 * Run agent using Copilot SDK
 *
 * This creates a Copilot session and sends the prompt, letting Copilot CLI
 * handle tool execution natively (platform-aware bash/PowerShell).
 */
export async function runCopilotSdkAgent(
  params: CopilotSdkRunnerParams,
): Promise<CopilotSdkRunnerResult> {
  const started = Date.now();

  const CopilotClientClass = await getCopilotClient();
  const client = new CopilotClientClass({
    cwd: params.workspaceDir,
    autoStart: true,
    autoRestart: false,
  });

  let session: CopilotSession | null = null;
  const collectedText: string[] = [];
  let stopReason: string | undefined;
  let aborted = false;

  try {
    // Resolve model - default to claude-opus-4.5 for Copilot
    const model = params.model?.trim() || COPILOT_SDK_DEFAULT_MODEL;

    const sessionConfig: SessionConfig = {
      model,
      streaming: Boolean(params.streamParams?.onText),
    };

    // Add system prompt if provided
    if (params.extraSystemPrompt?.trim()) {
      sessionConfig.systemMessage = {
        mode: "append",
        content: params.extraSystemPrompt.trim(),
      };
    }

    log.info(`Creating Copilot session: model=${model} workspace=${params.workspaceDir}`);
    session = await client.createSession(sessionConfig);

    // Set up streaming handlers if provided
    if (params.streamParams?.onText) {
      session.on((event: SessionEvent) => {
        if (event.type === "assistant.message_delta") {
          const delta = (event.data as { deltaContent?: string })?.deltaContent;
          if (delta) {
            collectedText.push(delta);
            params.streamParams?.onText?.(delta);
          }
        }
        if (event.type === "tool.execution_start") {
          const data = event.data as { toolName?: string; arguments?: unknown };
          params.streamParams?.onToolStart?.(
            data.toolName ?? "unknown",
            data.arguments,
          );
        }
        if (event.type === "tool.execution_complete") {
          const data = event.data as { toolName?: string; result?: unknown };
          params.streamParams?.onToolEnd?.(
            data.toolName ?? "unknown",
            data.result,
          );
        }
      });
    }

    // Send the prompt and wait for completion
    const response = await session.sendAndWait(
      { prompt: params.prompt },
      params.timeoutMs ?? 120_000,
    );

    // Extract response
    if (response?.data?.content) {
      if (!params.streamParams?.onText) {
        // Non-streaming: content comes all at once
        collectedText.push(response.data.content);
      }
    }

    stopReason = "completed";

  } catch (error) {
    log.error(`Copilot SDK error: ${error}`);

    // Check if it was a timeout/abort
    if (error instanceof Error && error.message.includes("timeout")) {
      aborted = true;
      stopReason = "timeout";
    }

    // Return error as payload
    const errorMessage = error instanceof Error ? error.message : String(error);
    return {
      payloads: [{ text: `Copilot SDK error: ${errorMessage}`, isError: true }],
      meta: buildMeta({
        started,
        sessionId: params.sessionId,
        model: params.model ?? COPILOT_SDK_DEFAULT_MODEL,
        aborted,
        stopReason: "error",
      }),
    };
  } finally {
    // Clean up
    try {
      await client.stop();
    } catch {
      // Ignore cleanup errors
    }
  }

  const finalText = collectedText.join("");

  return {
    payloads: finalText.trim() ? [{ text: finalText.trim() }] : undefined,
    meta: buildMeta({
      started,
      sessionId: params.sessionId,
      model: params.model ?? COPILOT_SDK_DEFAULT_MODEL,
      aborted,
      stopReason,
    }),
  };
}

function buildMeta(params: {
  started: number;
  sessionId: string;
  model: string;
  usage?: { input?: number; output?: number };
  aborted?: boolean;
  stopReason?: string;
}): EmbeddedPiRunMeta {
  return {
    durationMs: Date.now() - params.started,
    agentMeta: {
      sessionId: params.sessionId,
      provider: "copilot-sdk",
      model: params.model,
      usage: params.usage,
    },
    aborted: params.aborted,
    stopReason: params.stopReason,
  };
}

/**
 * Default models available via Copilot SDK
 */
export const COPILOT_SDK_MODELS = [
  "claude-opus-4.5",
  "claude-sonnet-4.5",
  "gpt-4.1",
  "gpt-4.1-mini",
  "gpt-4.1-nano",
  "gpt-4o",
  "o1",
  "o1-mini",
  "o3-mini",
] as const;

/** Default model for Copilot SDK sessions */
export const COPILOT_SDK_DEFAULT_MODEL = "claude-opus-4.5";

/**
 * Check if a model ID is a Copilot SDK model
 */
export function isCopilotSdkModel(modelId: string): boolean {
  const normalized = modelId.toLowerCase().trim();
  return COPILOT_SDK_MODELS.some((m) => normalized === m || normalized.startsWith(`${m}-`));
}
