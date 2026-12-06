package com.example.myapp;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

import java.io.ObjectOutputStream;
import java.util.Collections;
import java.util.HashSet;

@RestController
@RequestMapping("/api/v1")
public class PingController {


    @GetMapping("/status")
    public String getStatus(){
        Collections.synchronizedCollection(new HashSet<>());
        ObjectOutputStream os = null;
        return "Success";
    }
}
