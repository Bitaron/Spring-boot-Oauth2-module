package io.github.bitaron.authserver.controller;

import jakarta.servlet.http.HttpServletRequest;
import org.springframework.security.authentication.BadCredentialsException;
import org.springframework.security.core.AuthenticationException;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RequestParam;

@Controller
public class LoginController {

    @GetMapping("/login")
    public String login(
        @RequestParam(value = "error", required = false) String error,
        @RequestParam(value = "logout", required = false) String logout,
        Model model,
        HttpServletRequest request
    ) {
        if (error != null) {
            AuthenticationException exception = 
                (AuthenticationException) request.getSession().getAttribute("SPRING_SECURITY_LAST_EXCEPTION");
            
            String errorMessage = "Invalid username or password";
            if (exception instanceof BadCredentialsException) {
                errorMessage = "Invalid username or password. Please try again.";
            }
            
            model.addAttribute("error", errorMessage);
        }
        
        if (logout != null) {
            model.addAttribute("message", "You have been logged out successfully.");
        }
        
        return "login";
    }
}
