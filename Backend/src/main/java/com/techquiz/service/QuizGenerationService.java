package com.techquiz.service;

import com.fasterxml.jackson.databind.DeserializationFeature;
import com.fasterxml.jackson.databind.JsonNode;
import com.fasterxml.jackson.databind.ObjectMapper;
import com.techquiz.dto.QuestionDTO;
import com.techquiz.dto.QuizResponse;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Service;

import java.net.URI;
import java.net.http.HttpClient;
import java.net.http.HttpRequest;
import java.net.http.HttpResponse;
import java.time.Duration;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.HashSet;
import java.util.List;
import java.util.Map;
import java.util.Set;

@Service
public class QuizGenerationService {

    private static final Logger logger = LoggerFactory.getLogger(QuizGenerationService.class);

    private static final int TOTAL_QUESTIONS = 20;
    private static final int MAX_RETRIES = 4;
    private static final Duration REQUEST_TIMEOUT = Duration.ofSeconds(90);

    private final ObjectMapper objectMapper = new ObjectMapper()
            .configure(DeserializationFeature.FAIL_ON_UNKNOWN_PROPERTIES, false);

    private final HttpClient httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(20))
            .build();

    @Value("${quiz.ai.provider:gemini}")
    private String provider;

    // OpenAI configs
    @Value("${quiz.ai.openai.api-key:}")
    private String openAiApiKey;

    @Value("${quiz.ai.openai.model:gpt-4o-mini}")
    private String openAiModel;

    @Value("${quiz.ai.openai.url:https://api.openai.com/v1/chat/completions}")
    private String openAiUrl;

    // Azure OpenAI configs
    @Value("${quiz.ai.azure.api-key:}")
    private String azureApiKey;

    @Value("${quiz.ai.azure.endpoint:}")
    private String azureEndpoint;

    @Value("${quiz.ai.azure.deployment-name:gpt-4o-mini}")
    private String azureDeploymentName;

    @Value("${quiz.ai.azure.api-version:2024-02-15-preview}")
    private String azureApiVersion;

    // Gemini configs (default empty so the app still starts with another provider)
    @Value("${gemini.api.key:}")
    private String geminiApiKey;

    @Value("${gemini.model:gemini-3.5-flash-lite}")
    private String geminiModel;

    @Value("${gemini.url:https://generativelanguage.googleapis.com/v1beta}")
    private String geminiUrl;

    /** Errors that retrying cannot fix (bad key, bad model name, blocked prompt...). */
    private static class NonRetryableException extends RuntimeException {
        NonRetryableException(String message) {
            super(message);
        }
    }

    public QuizResponse generateQuiz(String domain, String difficulty) {
        List<QuestionDTO> collected = new ArrayList<>();
        Set<String> seen = new HashSet<>();
        Exception lastException = null;

        for (int attempt = 1; attempt <= MAX_RETRIES && collected.size() < TOTAL_QUESTIONS; attempt++) {
            int needed = TOTAL_QUESTIONS - collected.size();
            try {
                logger.info("Attempt {} - requesting {} questions for domain: {}, difficulty: {}",
                        attempt, needed, domain, difficulty);

                String rawJson = fetchQuizFromAI(domain, difficulty, needed);
                List<QuestionDTO> valid = parseAndValidate(rawJson);

                for (QuestionDTO q : valid) {
                    if (collected.size() >= TOTAL_QUESTIONS) {
                        break;
                    }
                    // Duplicate check (across attempts too)
                    if (seen.add(q.getQuestion().trim().toLowerCase())) {
                        collected.add(q);
                    }
                }
                logger.info("Attempt {} done. Collected {}/{} valid unique questions.",
                        attempt, collected.size(), TOTAL_QUESTIONS);

            } catch (NonRetryableException e) {
                logger.error("Non-retryable error: {}", e.getMessage());
                throw new RuntimeException("Quiz generation failed: " + e.getMessage(), e);
            } catch (Exception e) {
                logger.error("Error generating quiz on attempt {}: {}", attempt, e.getMessage());
                lastException = e;
            }

            if (collected.size() < TOTAL_QUESTIONS && attempt < MAX_RETRIES) {
                sleepBackoff(attempt);
            }
        }

        if (collected.size() == TOTAL_QUESTIONS) {
            logger.info("Successfully generated {} questions for domain: {}", TOTAL_QUESTIONS, domain);
            QuizResponse response = new QuizResponse();
            response.setQuestions(collected);
            return response;
        }

        throw new RuntimeException("Failed to generate a valid quiz after " + MAX_RETRIES
                + " attempts. Got " + collected.size() + "/" + TOTAL_QUESTIONS + " valid questions. Reason: "
                + (lastException != null ? lastException.getMessage() : "AI returned too few valid questions"));
    }

    private void sleepBackoff(int attempt) {
        try {
            Thread.sleep(1000L * attempt);
        } catch (InterruptedException ie) {
            Thread.currentThread().interrupt();
            throw new RuntimeException("Quiz generation interrupted", ie);
        }
    }

    private String fetchQuizFromAI(String domain, String difficulty, int count) throws Exception {
        String systemPrompt = "You are a professional computer science examiner. Generate a quiz of exactly " + count
                + " multiple-choice questions about the domain: '" + domain + "' at the difficulty level: '"
                + difficulty + "'.\n"
                + "Guidelines:\n"
                + "1. Generate exactly " + count + " questions.\n"
                + "2. There must be no duplicate questions.\n"
                + "3. Each question must be practical and interview-oriented.\n"
                + "4. The difficulty level of all questions must strictly match the selected level: " + difficulty + ".\n"
                + "5. Provide exactly 4 options for every question.\n"
                + "6. Provide exactly one correctAnswer which MUST match one of the 4 options verbatim.\n"
                + "7. Return ONLY valid JSON in the format below. Do NOT wrap the JSON in markdown formatting "
                + "(like ```json ... ```). Return the raw JSON string directly.\n\n"
                + "Required JSON Format:\n"
                + "{\n"
                + "  \"questions\": [\n"
                + "    {\n"
                + "      \"question\": \"Question text here\",\n"
                + "      \"options\": [\"Option A\", \"Option B\", \"Option C\", \"Option D\"],\n"
                + "      \"correctAnswer\": \"Option B\"\n"
                + "    }\n"
                + "  ]\n"
                + "}";

        String userPrompt = "Generate the quiz containing exactly " + count + " questions for "
                + domain + " (" + difficulty + ").";

        if ("gemini".equalsIgnoreCase(provider)) {
            return fetchQuizFromGemini(systemPrompt, userPrompt);
        }
        return fetchQuizFromOpenAiCompatible(systemPrompt, userPrompt);
    }

    private String fetchQuizFromOpenAiCompatible(String systemPrompt, String userPrompt) throws Exception {
        boolean isAzure = "azure".equalsIgnoreCase(provider);

        Map<String, Object> requestBody = new HashMap<>();
        if (!isAzure) {
            // Azure takes the deployment from the URL, not the body
            requestBody.put("model", openAiModel);
            requestBody.put("response_format", Map.of("type", "json_object"));
        }

        List<Map<String, String>> messages = new ArrayList<>();
        messages.add(Map.of("role", "system", "content", systemPrompt));
        messages.add(Map.of("role", "user", "content", userPrompt));
        requestBody.put("messages", messages);
        requestBody.put("temperature", 0.7);

        String requestBodyJson = objectMapper.writeValueAsString(requestBody);

        URI targetUri;
        String apiKey;
        if (isAzure) {
            apiKey = azureApiKey;
            String cleanEndpoint = azureEndpoint.endsWith("/")
                    ? azureEndpoint.substring(0, azureEndpoint.length() - 1)
                    : azureEndpoint;
            targetUri = URI.create(String.format("%s/openai/deployments/%s/chat/completions?api-version=%s",
                    cleanEndpoint, azureDeploymentName, azureApiVersion));
        } else {
            apiKey = openAiApiKey;
            targetUri = URI.create(openAiUrl);
        }

        if (apiKey == null || apiKey.trim().isEmpty()) {
            throw new NonRetryableException("API key for provider '" + provider
                    + "' is missing. Configure it in application.properties or environment variables.");
        }

        HttpRequest.Builder requestBuilder = HttpRequest.newBuilder()
                .uri(targetUri)
                .timeout(REQUEST_TIMEOUT)
                .header("Content-Type", "application/json")
                .POST(HttpRequest.BodyPublishers.ofString(requestBodyJson));

        if (isAzure) {
            requestBuilder.header("api-key", apiKey);
        } else {
            requestBuilder.header("Authorization", "Bearer " + apiKey);
        }

        HttpResponse<String> response = httpClient.send(requestBuilder.build(), HttpResponse.BodyHandlers.ofString());
        checkStatus(response, "AI provider");

        JsonNode root = objectMapper.readTree(response.body());
        JsonNode choices = root.path("choices");
        if (!choices.isArray() || choices.isEmpty()) {
            throw new RuntimeException("No response choices returned from AI API");
        }
        JsonNode firstChoice = choices.get(0);
        if ("length".equals(firstChoice.path("finish_reason").asText())) {
            throw new RuntimeException("AI response was truncated (finish_reason=length)");
        }
        String content = firstChoice.path("message").path("content").asText("");
        if (content.trim().isEmpty()) {
            throw new RuntimeException("AI API content is empty");
        }
        return content;
    }

    private String fetchQuizFromGemini(String systemPrompt, String userPrompt) throws Exception {
        if (geminiApiKey == null || geminiApiKey.trim().isEmpty()) {
            throw new NonRetryableException(
                    "Gemini API key is missing. Set gemini.api.key (e.g. gemini.api.key=${GEMINI_API_KEY}).");
        }

        Map<String, Object> requestBody = new HashMap<>();

        requestBody.put("contents", List.of(
                Map.of("role", "user", "parts", List.of(Map.of("text", userPrompt)))));

        requestBody.put("systemInstruction", Map.of("parts", List.of(Map.of("text", systemPrompt))));

        Map<String, Object> generationConfig = new HashMap<>();
        generationConfig.put("responseMimeType", "application/json");
        generationConfig.put("temperature", 0.7);
        generationConfig.put("maxOutputTokens", 8192);
        requestBody.put("generationConfig", generationConfig);

        String requestBodyJson = objectMapper.writeValueAsString(requestBody);

        // Key goes in a header, NOT the URL, so it can't leak into logs/stack traces
        String url = geminiUrl + "/models/" + geminiModel + ":generateContent";

        HttpRequest request = HttpRequest.newBuilder()
                .uri(URI.create(url))
                .timeout(REQUEST_TIMEOUT)
                .header("Content-Type", "application/json")
                .header("x-goog-api-key", geminiApiKey)
                .POST(HttpRequest.BodyPublishers.ofString(requestBodyJson))
                .build();

        HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
        checkStatus(response, "Gemini");

        JsonNode root = objectMapper.readTree(response.body());

        // Prompt blocked entirely
        String blockReason = root.path("promptFeedback").path("blockReason").asText("");
        if (!blockReason.isEmpty()) {
            throw new NonRetryableException("Gemini blocked the prompt: " + blockReason);
        }

        JsonNode candidates = root.path("candidates");
        if (!candidates.isArray() || candidates.isEmpty()) {
            throw new RuntimeException("No response candidates returned from Gemini API");
        }

        JsonNode candidate = candidates.get(0);
        String finishReason = candidate.path("finishReason").asText("");
        if ("MAX_TOKENS".equals(finishReason)) {
            throw new RuntimeException("Gemini response was truncated (MAX_TOKENS)");
        }

        JsonNode parts = candidate.path("content").path("parts");
        if (!parts.isArray() || parts.isEmpty()) {
            throw new RuntimeException("No content parts returned by Gemini (finishReason=" + finishReason + ")");
        }

        // Join all text parts (skip any "thought" parts)
        StringBuilder sb = new StringBuilder();
        for (JsonNode part : parts) {
            if (part.path("thought").asBoolean(false)) {
                continue;
            }
            sb.append(part.path("text").asText(""));
        }

        String content = sb.toString();
        if (content.trim().isEmpty()) {
            throw new RuntimeException("Gemini API content text is empty");
        }
        return content;
    }

    /** Throws a retryable or non-retryable exception depending on the HTTP status. */
    private void checkStatus(HttpResponse<String> response, String name) {
        int status = response.statusCode();
        if (status == 200) {
            return;
        }
        String body = response.body();
        logger.error("{} HTTP error. Status: {}, Response: {}", name, status, body);

        String message = name + " returned HTTP " + status + ": " + body;
        // 429 (rate limit), 408 and 5xx are worth retrying; other 4xx are config/request problems
        boolean retryable = status == 429 || status == 408 || status >= 500;
        if (retryable) {
            throw new RuntimeException(message);
        }
        throw new NonRetryableException(message
                + (status == 404 ? " (check the model name)" : "")
                + ((status == 401 || status == 403) ? " (check the API key)" : ""));
    }

    private List<QuestionDTO> parseAndValidate(String rawJson) throws Exception {
        String cleanJson = rawJson.trim();

        // Strip markdown fences if the model added them anyway
        if (cleanJson.startsWith("```json")) {
            cleanJson = cleanJson.substring(7);
        } else if (cleanJson.startsWith("```")) {
            cleanJson = cleanJson.substring(3);
        }
        if (cleanJson.endsWith("```")) {
            cleanJson = cleanJson.substring(0, cleanJson.length() - 3);
        }
        cleanJson = cleanJson.trim();

        QuizResponse parsed = objectMapper.readValue(cleanJson, QuizResponse.class);
        if (parsed == null || parsed.getQuestions() == null) {
            throw new RuntimeException("Parsed QuizResponse is null or questions list is missing");
        }

        List<QuestionDTO> validated = new ArrayList<>();
        Set<String> seenInBatch = new HashSet<>();

        for (QuestionDTO q : parsed.getQuestions()) {
            if (q == null || q.getQuestion() == null || q.getQuestion().trim().isEmpty()) {
                continue;
            }
            if (q.getOptions() == null || q.getOptions().size() != 4) {
                continue;
            }
            if (q.getCorrectAnswer() == null || q.getCorrectAnswer().trim().isEmpty()) {
                continue;
            }
            // Options must be non-empty and distinct
            Set<String> distinctOptions = new HashSet<>();
            boolean optionsOk = true;
            for (String option : q.getOptions()) {
                if (option == null || option.trim().isEmpty() || !distinctOptions.add(option.trim())) {
                    optionsOk = false;
                    break;
                }
            }
            if (!optionsOk) {
                continue;
            }
            // Duplicate question within this batch
            if (!seenInBatch.add(q.getQuestion().trim().toLowerCase())) {
                continue;
            }

            // correctAnswer must match one of the options
            boolean answerMatches = false;
            for (String option : q.getOptions()) {
                if (option.trim().equals(q.getCorrectAnswer().trim())) {
                    q.setCorrectAnswer(option); // normalize to the exact option text
                    answerMatches = true;
                    break;
                }
            }
            if (answerMatches) {
                validated.add(q);
            }
        }
        return validated;
    }
}