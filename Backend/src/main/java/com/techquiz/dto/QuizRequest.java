package com.techquiz.dto;

import jakarta.validation.constraints.NotBlank;

public class QuizRequest {

    @NotBlank(message = "Domain is required")
    private String domain;

    @NotBlank(message = "Difficulty is required")
    private String difficulty;

    public QuizRequest() {}

    public QuizRequest(String domain, String difficulty) {
        this.domain = domain;
        this.difficulty = difficulty;
    }

    public String getDomain() {
        return domain;
    }

    public void setDomain(String domain) {
        this.domain = domain;
    }

    public String getDifficulty() {
        return difficulty;
    }

    public void setDifficulty(String difficulty) {
        this.difficulty = difficulty;
    }
}
