import type { OrgEvaluationModelsResponse } from "@/types";

/**
 * Backend evaluation model registry.
 *
 * NOTE:
 * - Keep this base list in sync with models actually supported by the inference service.
 * - Every model in BaseEvaluationModelRegistry must be runnable by inference.
 * - This list is intentionally the user-facing allowlist (it may be a strict subset of inference capabilities).
 * - Additional dev-only models (e.g. LocalDevFakeEvaluationModel) may be appended in development and are not backed by the inference service.
 */
const BaseEvaluationModelRegistry: OrgEvaluationModelsResponse = {
  evaluationModels: [
    {
      id: "gpt-oss-20b",
      displayName: "GPT-OSS 20B",
      description: "20B parameter open-source model, a strong alternative to GPT-4.",
      provider: "OpenAI",
    },
    {
      id: "nova-micro",
      displayName: "Nova Micro",
      description: "A micro model for lightweight evaluations.",
      provider: "Amazon",
    },
    {
      id: "claude-sonnet-4-6",
      displayName: "Claude Sonnet 4.6",
      description: "A model for complex evaluations.",
      provider: "Anthropic",
    },
    {
      id: "deepseek-r1",
      displayName: "DeepSeek R1",
      description: "A versatile model for a wide range of evaluation tasks.",
      provider: "DeepSeek",
    },
    {
      id: "gpt-5-mini",
      displayName: "GPT-5 mini",
      description: "Fast and cost-efficient default model.",
      provider: "OpenAI",
    },
    {
      id: "gpt-5-nano",
      displayName: "GPT-5 nano",
      description: "Most cost-efficient model.",
      provider: "OpenAI",
    },
    {
      id: "llama-3-1-70b",
      displayName: "LLaMA 3.1 70B",
      description: "LLaMA 3.1 with 70B parameters, a strong open-source model.",
      provider: "Meta",
      defaultParameters: {
        maxNewTokens: 2048,
      },
    },
  ],
  defaultEvaluationModelID: "gpt-oss-20b",
};

const LocalDevFakeEvaluationModel: OrgEvaluationModelsResponse["evaluationModels"][number] = {
  id: "fake",
  displayName: "Fake model",
  description: "Local development model that returns synthetic responses.",
  provider: "Internal",
};

export function loadEvaluationModelRegistry(): OrgEvaluationModelsResponse {
  if (process.env.NODE_ENV === "development") {
    return {
      ...BaseEvaluationModelRegistry,
      evaluationModels: [...BaseEvaluationModelRegistry.evaluationModels, LocalDevFakeEvaluationModel],
    };
  }

  return BaseEvaluationModelRegistry;
}
