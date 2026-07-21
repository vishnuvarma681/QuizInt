package com.techquiz.service;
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
import java.util.List;
import java.util.Map;
@Service
public class QuizGenerationService {
    private static final Logger logger = LoggerFactory.getLogger(QuizGenerationService.class);
    private final ObjectMapper objectMapper = new ObjectMapper();
    private final HttpClient httpClient = HttpClient.newBuilder()
            .connectTimeout(Duration.ofSeconds(20))
            .build();
    @Value("${quiz.ai.provider:standard}")
    private String provider;
    // OpenAI Configs
    @Value("${quiz.ai.openai.api-key:}")
    private String openAiApiKey;
    @Value("${quiz.ai.openai.model:gpt-4o-mini}")
    private String openAiModel;
    @Value("${quiz.ai.openai.url:https://api.openai.com/v1/chat/completions}")
    private String openAiUrl;
    // Azure OpenAI Configs
    @Value("${quiz.ai.azure.api-key:}")
    private String azureApiKey;
    @Value("${quiz.ai.azure.endpoint:}")
    private String azureEndpoint;
    @Value("${quiz.ai.azure.deployment-name:gpt-4o-mini}")
    private String azureDeploymentName;
    @Value("${quiz.ai.azure.api-version:2024-02-15-preview}")
    private String azureApiVersion;
    // Gemini Configs
    @Value("${gemini.api.key:}")
    private String geminiApiKey;
    @Value("${gemini.model:gemini-3.1-flash-lite}")
    private String geminiModel;
    @Value("${gemini.url:https://generativelanguage.googleapis.com/v1beta}")
    private String geminiUrl;
    public QuizResponse generateQuiz(String domain, String difficulty) {
        int maxRetries = 3;
        Exception lastException = null;
        for (int i = 0; i < maxRetries; i++) {
            try {
                logger.info("Attempt {} to generate quiz for domain: {}, difficulty: {}", i + 1, domain, difficulty);
                String rawJson = fetchQuizFromAI(domain, difficulty);
                QuizResponse response = parseAndValidateQuizResponse(rawJson);
                if (response != null && response.getQuestions() != null && response.getQuestions().size() == 20) {
                    logger.info("Successfully generated 20 questions for domain: {}", domain);
                    return response;
                }
                logger.warn("Attempt {} returned invalid quiz format or incorrect number of questions. Retrying...", i + 1);
            } catch (Exception e) {
                logger.error("Error generating quiz on attempt {}: {}", i + 1, e.getMessage(), e);
                lastException = e;
            }
        }
        // Fallback: If AI fails after all retries, throw an exception or return a structured fallback response.
        throw new RuntimeException("Failed to generate a valid quiz from AI after " + maxRetries + " attempts. Reason: " +
                (lastException != null ? lastException.getMessage() : "Unknown AI Output Error"));
    }
    private String fetchQuizFromAI(String domain, String difficulty) throws Exception {
        String systemPrompt = "You are a professional computer science examiner. Generate a quiz of exactly 20 multiple-choice questions " +
                "about the domain: '" + domain + "' at the difficulty level: '" + difficulty + "'. " +
                "Guidelines:\n" +
                "1. Generate exactly 20 questions.\n" +
                "2. There must be no duplicate questions.\n" +
                "3. Each question must be practical and interview-oriented.\n" +
                "4. The difficulty level of all questions must strictly match the selected level: " + difficulty + ".\n" +
                "5. Provide exactly 4 options for every question.\n" +
                "6. Provide exactly one correctAnswer which MUST match one of the 4 options verbatim.\n" +
                "7. Return ONLY valid JSON in the format below. Do NOT wrap the JSON in markdown formatting (like ```json ... ```). " +
                "Return the raw JSON string directly.\n\n" +
                "Required JSON Format:\n" +
                "{\n" +
                "  \"questions\": [\n" +
                "    {\n" +
                "      \"question\": \"Question text here\",\n" +
                "      \"options\": [\"Option A\", \"Option B\", \"Option C\", \"Option D\"],\n" +
                "      \"correctAnswer\": \"Option B\"\n" +
                "    }\n" +
                "  ]\n" +
                "}";
        String userPrompt = "Generate the quiz containing exactly 20 questions for " + domain + " (" + difficulty + ").";
        if ("gemini".equalsIgnoreCase(provider)) {
            return fetchQuizFromGemini(systemPrompt, userPrompt);
        }
        // Construct Chat Completion request payload
        Map<String, Object> requestBody = new HashMap<>();
        if ("azure".equalsIgnoreCase(provider)) {
            // Azure OpenAI doesn't always require model parameter in body, as deployment is in URL
            // but we can put messages
        } else {
            requestBody.put("model", openAiModel);
        }

        List<Map<String, String>> messages = new ArrayList<>();
        messages.add(Map.of("role", "system", "content", systemPrompt));
        messages.add(Map.of("role", "user", "content", userPrompt));
        requestBody.put("messages", messages);
        requestBody.put("temperature", 0.7);
        // Standard OpenAI has response_format for JSON mode
        if (!"azure".equalsIgnoreCase(provider)) {
            requestBody.put("response_format", Map.of("type", "json_object"));
        }
        String requestBodyJson = objectMapper.writeValueAsString(requestBody);
        URI targetUri;
        String apiKey;
        boolean isAzure = "azure".equalsIgnoreCase(provider);
        if (isAzure) {
            apiKey = azureApiKey;
            String cleanEndpoint = azureEndpoint.endsWith("/") ? azureEndpoint.substring(0, azureEndpoint.length() - 1) : azureEndpoint;
            String url = String.format("%s/openai/deployments/%s/chat/completions?api-version=%s",
                    cleanEndpoint, azureDeploymentName, azureApiVersion);
            targetUri = URI.create(url);
        } else {
            apiKey = openAiApiKey;
            targetUri = URI.create(openAiUrl);
        }
        if (apiKey == null || apiKey.trim().isEmpty()) {
            throw new IllegalArgumentException("API Key for " + provider + " OpenAI is missing! Please configure it in application.properties.");
        }
        HttpRequest.Builder requestBuilder = HttpRequest.newBuilder()
                .uri(targetUri)
                .header("Content-Type", "application/json")
                .POST(HttpRequest.BodyPublishers.ofString(requestBodyJson));
        if (isAzure) {
            requestBuilder.header("api-key", apiKey);
        } else {
            requestBuilder.header("Authorization", "Bearer " + apiKey);
        }
        HttpRequest request = requestBuilder.build();
        HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
        if (response.statusCode() != 200) {
            logger.error("AI API HTTP Error. Status: {}, Response: {}", response.statusCode(), response.body());
            throw new RuntimeException("AI provider returned HTTP status " + response.statusCode() + ": " + response.body());
        }
        // Parse AI response envelope
        Map<?, ?> responseMap = objectMapper.readValue(response.body(), Map.class);
        List<?> choices = (List<?>) responseMap.get("choices");
        if (choices == null || choices.isEmpty()) {
            throw new RuntimeException("No response choices returned from AI API");
        }
        Map<?, ?> choice = (Map<?, ?>) choices.get(0);
        Map<?, ?> message = (Map<?, ?>) choice.get("message");
        if (message == null) {
            throw new RuntimeException("No message returned from AI API choice");
        }
        String content = (String) message.get("content");
        if (content == null || content.trim().isEmpty()) {
            throw new RuntimeException("AI API content is empty");
        }
        return content;
    }
    private String fetchQuizFromGemini(String systemPrompt, String userPrompt) throws Exception {
        Map<String, Object> requestBody = new HashMap<>();
        // contents
        List<Map<String, Object>> contentsList = new ArrayList<>();
        Map<String, Object> contentMap = new HashMap<>();
        List<Map<String, String>> partsList = new ArrayList<>();
        partsList.add(Map.of("text", userPrompt));
        contentMap.put("parts", partsList);
        contentsList.add(contentMap);
        requestBody.put("contents", contentsList);
        // systemInstruction
        Map<String, Object> systemInstructionMap = new HashMap<>();
        List<Map<String, String>> systemPartsList = new ArrayList<>();
        systemPartsList.add(Map.of("text", systemPrompt));
        systemInstructionMap.put("parts", systemPartsList);
        requestBody.put("systemInstruction", systemInstructionMap);
        // generationConfig
        Map<String, Object> generationConfigMap = new HashMap<>();
        generationConfigMap.put("responseMimeType", "application/json");
        requestBody.put("generationConfig", generationConfigMap);
        String requestBodyJson = objectMapper.writeValueAsString(requestBody);
        if (geminiApiKey == null || geminiApiKey.trim().isEmpty()) {
            throw new IllegalArgumentException("Gemini API Key is missing! Please configure gemini.api.key in application.properties.");
        }
        String url = geminiUrl + "/models/" + geminiModel + ":generateContent";
        if (!url.contains("key=")) {
            url = url + (url.contains("?") ? "&" : "?") + "key=" + geminiApiKey;
        }
        URI targetUri = URI.create(url);
        HttpRequest request = HttpRequest.newBuilder()
                .uri(targetUri)
                .header("Content-Type", "application/json")
                .POST(HttpRequest.BodyPublishers.ofString(requestBodyJson))
                .build();
        HttpResponse<String> response = httpClient.send(request, HttpResponse.BodyHandlers.ofString());
        if (response.statusCode() != 200) {
            logger.error("Gemini API HTTP Error. Status: {}, Response: {}", response.statusCode(), response.body());
            throw new RuntimeException("Gemini provider returned HTTP status " + response.statusCode() + ": " + response.body());
        }
        // Parse Gemini response
        Map<?, ?> responseMap = objectMapper.readValue(response.body(), Map.class);
        List<?> candidates = (List<?>) responseMap.get("candidates");
        if (candidates == null || candidates.isEmpty()) {
            throw new RuntimeException("No response candidates returned from Gemini API");
        }
        Map<?, ?> candidate = (Map<?, ?>) candidates.get(0);
        Map<?, ?> contentObj = (Map<?, ?>) candidate.get("content");
        if (contentObj == null) {
            throw new RuntimeException("No content returned in Gemini API candidate");
        }
        List<?> parts = (List<?>) contentObj.get("parts");
        if (parts == null || parts.isEmpty()) {
            throw new RuntimeException("No parts returned in Gemini API candidate content");
        }
        Map<?, ?> part = (Map<?, ?>) parts.get(0);
        String content = (String) part.get("text");
        if (content == null || content.trim().isEmpty()) {
            throw new RuntimeException("Gemini API content text is empty");
        }
        return content;
    }
    private QuizResponse parseAndValidateQuizResponse(String rawJson) throws Exception {
        String cleanJson = rawJson.trim();
        // Clean up markdown block if the model didn't follow the instruction
        if (cleanJson.startsWith("```json")) {
            cleanJson = cleanJson.substring(7);
        } else if (cleanJson.startsWith("```")) {
            cleanJson = cleanJson.substring(3);
        }
        if (cleanJson.endsWith("```")) {
            cleanJson = cleanJson.substring(0, cleanJson.length() - 3);
        }
        cleanJson = cleanJson.trim();
        QuizResponse response = objectMapper.readValue(cleanJson, QuizResponse.class);
        if (response == null || response.getQuestions() == null) {
            throw new RuntimeException("Parsed QuizResponse is null or questions list is missing");
        }
        List<QuestionDTO> questions = response.getQuestions();
        List<QuestionDTO> validatedQuestions = new ArrayList<>();
        for (QuestionDTO q : questions) {
            // Validation rules:
            // 1. Question text is not empty
            // 2. Options are exactly 4
            // 3. correctAnswer is not empty and matches one of the options
            if (q.getQuestion() == null || q.getQuestion().trim().isEmpty()) {
                continue;
            }
            if (q.getOptions() == null || q.getOptions().size() != 4) {
                continue;
            }
            if (q.getCorrectAnswer() == null || q.getCorrectAnswer().trim().isEmpty()) {
                continue;
            }
            // Verify correctAnswer matches one of the options
            boolean answerMatches = false;
            for (String option : q.getOptions()) {
                if (option != null && option.trim().equals(q.getCorrectAnswer().trim())) {
                    answerMatches = true;
                    // Normalize exact casing
                    q.setCorrectAnswer(option);
                    break;
                }
            }
            if (answerMatches) {
                validatedQuestions.add(q);
            }
        }
        response.setQuestions(validatedQuestions);
        return response;
    }
}
