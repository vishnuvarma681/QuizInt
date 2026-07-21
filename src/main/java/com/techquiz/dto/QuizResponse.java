package com.techquiz.dto;

import java.util.List;

public class QuizResponse {

    private List<QuestionDTO> questions;

    public QuizResponse() {}

    public QuizResponse(List<QuestionDTO> questions) {
        this.questions = questions;
    }

    public List<QuestionDTO> getQuestions() {
        return questions;
    }

    public void setQuestions(List<QuestionDTO> questions) {
        this.questions = questions;
    }
}
