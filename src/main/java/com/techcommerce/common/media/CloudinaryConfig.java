package com.techcommerce.common.media;

import com.cloudinary.Cloudinary;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import org.springframework.util.StringUtils;

import java.util.HashMap;
import java.util.Map;

@Configuration
public class CloudinaryConfig {

    @Bean
    public Cloudinary cloudinary(
            @Value("${app.cloudinary.cloud-name:}") String cloudName,
            @Value("${app.cloudinary.api-key:}") String apiKey,
            @Value("${app.cloudinary.api-secret:}") String apiSecret
    ) {
        Map<String, Object> config = new HashMap<>();
        if (StringUtils.hasText(cloudName)) {
            config.put("cloud_name", cloudName.trim());
        }
        if (StringUtils.hasText(apiKey)) {
            config.put("api_key", apiKey.trim());
        }
        if (StringUtils.hasText(apiSecret)) {
            config.put("api_secret", apiSecret.trim());
        }
        config.put("secure", true);
        return new Cloudinary(config);
    }
}
