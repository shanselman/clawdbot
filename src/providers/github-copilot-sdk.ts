import type { ModelDefinitionConfig } from "../config/types.js";

/**
 * GitHub Copilot SDK integration
 * 
 * Provides deeper integration with GitHub Copilot beyond just the model provider.
 * Uses the @github/copilot-sdk for agentic capabilities, tool execution, and
 * programmatic Copilot agent integration.
 * 
 * @see https://github.com/github/copilot-sdk
 */

// Copilot SDK session configuration
export type CopilotSdkSessionConfig = {
  model?: string;
  temperature?: number;
  maxTokens?: number;
  customInstructions?: string;
};

// Tool definition for Copilot SDK
export type CopilotSdkTool = {
  name: string;
  description: string;
  parameters: {
    type: "object";
    properties: Record<string, {
      type: string;
      description: string;
      required?: boolean;
    }>;
    required?: string[];
  };
  handler: (args: Record<string, unknown>) => Promise<string | object>;
};

// Default models available via Copilot SDK
const COPILOT_SDK_MODELS = [
  "gpt-4o",
  "gpt-4.1",
  "gpt-4.1-mini",
  "gpt-4.1-nano",
  "o1",
  "o1-mini",
  "o3-mini",
] as const;

export function getCopilotSdkDefaultModels(): string[] {
  return [...COPILOT_SDK_MODELS];
}

/**
 * Build model definition for Copilot SDK models
 */
export function buildCopilotSdkModelDefinition(modelId: string): ModelDefinitionConfig {
  const id = modelId.trim();
  if (!id) throw new Error("Model id required");
  
  return {
    id,
    name: id,
    api: "openai-responses",
    reasoning: id.startsWith("o1") || id.startsWith("o3"),
    input: ["text", "image"],
    cost: { input: 0, output: 0, cacheRead: 0, cacheWrite: 0 },
    contextWindow: 128_000,
    maxTokens: 8192,
  };
}

/**
 * Check if the Copilot SDK is available
 */
export async function isCopilotSdkAvailable(): Promise<boolean> {
  try {
    await import("@github/copilot-sdk");
    return true;
  } catch {
    return false;
  }
}

/**
 * Copilot SDK integration info for status commands
 */
export function getCopilotSdkInfo(): {
  available: boolean;
  package: string;
  capabilities: string[];
} {
  return {
    available: false, // Will be updated after dependency is added
    package: "@github/copilot-sdk",
    capabilities: [
      "Agentic workflows",
      "Custom tool execution",
      "Multi-turn conversations",
      "File operations",
      "Command execution",
      "Streaming responses",
    ],
  };
}

/**
 * Example: Create a Copilot SDK session configuration
 * This would be expanded once we add the dependency
 */
export function createCopilotSdkSessionConfig(opts: {
  model?: string;
  temperature?: number;
  maxTokens?: number;
  systemPrompt?: string;
}): CopilotSdkSessionConfig {
  return {
    model: opts.model ?? "gpt-4o",
    temperature: opts.temperature ?? 0.7,
    maxTokens: opts.maxTokens ?? 4096,
    customInstructions: opts.systemPrompt,
  };
}

/**
 * Map Clawdbot tools to Copilot SDK tool format
 * This enables using Clawdbot's existing tool ecosystem with Copilot SDK
 */
export function mapClawdbotToolToCopilotSdk(tool: {
  name: string;
  description: string;
  parameters: unknown;
  execute: (args: Record<string, unknown>) => Promise<unknown>;
}): CopilotSdkTool {
  return {
    name: tool.name,
    description: tool.description,
    parameters: tool.parameters as CopilotSdkTool["parameters"],
    handler: async (args) => {
      const result = await tool.execute(args);
      return typeof result === "string" ? result : result as object;
    },
  };
}
