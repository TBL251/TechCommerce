package com.techcommerce.config;

import com.cloudinary.Cloudinary;
import com.cloudinary.utils.ObjectUtils;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.util.StringUtils;

@Configuration
public class CloudinaryConfig {

    @Bean
    public Cloudinary cloudinary(
            @Value("${app.cloudinary.cloud-name:}") String cloudName,
            @Value("${app.cloudinary.api-key:}") String apiKey,
            @Value("${app.cloudinary.api-secret:}") String apiSecret
    ) {
        String effectiveCloud = StringUtils.hasText(cloudName) ? cloudName.trim() : "techcommerce-demo";
        return new Cloudinary(ObjectUtils.asMap(
                "cloud_name", effectiveCloud,
                "api_key", StringUtils.hasText(apiKey) ? apiKey.trim() : "",
                "api_secret", StringUtils.hasText(apiSecret) ? apiSecret.trim() : "",
                "secure", true
        ));
    }
}
