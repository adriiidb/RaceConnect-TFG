package org.race_connect.race_connect.config;

import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.security.config.annotation.web.builders.HttpSecurity;
import org.springframework.security.web.SecurityFilterChain;

@Configuration
public class SecurityConfig {

    @Bean
    public SecurityFilterChain securityFilterChain(HttpSecurity http) throws Exception {

        http
                .cors(cors -> {}) // importante para permitir CORS config
                .csrf(csrf -> csrf.disable()) // necesario para APIs REST
                .authorizeHttpRequests(auth -> auth
                        .anyRequest().permitAll() // temporal para desarrollo
                );

        return http.build();
    }
}