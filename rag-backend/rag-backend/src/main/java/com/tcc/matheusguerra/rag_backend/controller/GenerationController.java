package com.tcc.matheusguerra.rag_backend.controller;
import java.util.List;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.bind.annotation.RestController;
import com.tcc.matheusguerra.rag_backend.dto.AskRequest;
import com.tcc.matheusguerra.rag_backend.dto.AskResponse;
import com.tcc.matheusguerra.rag_backend.service.RagGenerationService;

@RestController
@RequestMapping("/api/ask")
public class GenerationController{
    private final RagGenerationService generationService;
    public GenerationController(RagGenerationService generationService){
        this.generationService = generationService;
    } 
    @GetMapping
    public ResponseEntity<AskResponse> askGet(
        @RequestParam String question,
        @RequestParam(defaultValue = "5") int limit,
        @RequestParam(required = false) String corpus,
        @RequestParam (defaultValue = "false") boolean fullSearch
    ){
        AskResponse response = generationService.ask(question, limit, corpus, fullSearch);
        return ResponseEntity.ok(response);
    }

    @PostMapping
    public ResponseEntity<AskResponse> askPost(@RequestBody AskRequest request){
        AskResponse response = generationService.ask(request.question(), request.limit(), request.corpus(), request.fullSearch());
        return ResponseEntity.ok(response);
    }

    @GetMapping ("/sem-rag")
    public ResponseEntity<AskResponse> askWithoutRag(
        @RequestParam String question,
        @RequestParam (defaultValue = "false") boolean semPrompt
    ){
        return ResponseEntity.ok(generationService.askWithoutRag(question, !semPrompt));
    }

    @GetMapping ("/companies")
    public ResponseEntity<List<String>> getCompanies(){
        return ResponseEntity.ok(generationService.findAvailableCompanies());
    }
}