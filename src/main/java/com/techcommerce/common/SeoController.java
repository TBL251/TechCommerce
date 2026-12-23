package com.techcommerce.common;

import com.techcommerce.commerce.CommerceService;
import com.techcommerce.commerce.Product;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.ResponseBody;
import org.springframework.web.servlet.LocaleResolver;
import org.springframework.web.servlet.i18n.FixedLocaleResolver;

import java.util.Locale;

@Controller
public class SeoController {

    private final CommerceService commerceService;
    private final String publicUrl;

    public SeoController(
            CommerceService commerceService,
            @Value("${app.public-url:https://techcommerce.store}") String publicUrl
    ) {
        this.commerceService = commerceService;
        this.publicUrl = publicUrl.endsWith("/") ? publicUrl.substring(0, publicUrl.length() - 1) : publicUrl;
    }

    @Bean
    public LocaleResolver localeResolver() {
        return new FixedLocaleResolver(Locale.forLanguageTag("vi-VN"));
    }

    @GetMapping(value = "/sitemap.xml", produces = MediaType.APPLICATION_XML_VALUE)
    @ResponseBody
    public String sitemapXml() {
        StringBuilder xml = new StringBuilder();
        xml.append("<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n");
        xml.append("<urlset xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\">\n");
        appendUrl(xml, publicUrl + "/", "1.0");
        appendUrl(xml, publicUrl + "/products", "0.9");
        appendUrl(xml, publicUrl + "/stores", "0.8");
        for (Product p : commerceService.listActiveProducts()) {
            if (p.getSlug() != null && !p.getSlug().isBlank()) {
                appendUrl(xml, publicUrl + "/products/" + p.getSlug(), "0.8");
            }
        }
        xml.append("</urlset>\n");
        return xml.toString();
    }

    @GetMapping(value = "/robots.txt", produces = MediaType.TEXT_PLAIN_VALUE)
    @ResponseBody
    public String robotsTxt() {
        return "User-agent: *\nAllow: /\nDisallow: /admin/\nDisallow: /staff/\nDisallow: /auth/\nSitemap: "
                + publicUrl + "/sitemap.xml\n";
    }

    private static void appendUrl(StringBuilder xml, String loc, String priority) {
        xml.append("  <url><loc>")
                .append(loc.replace("&", "&amp;").replace("<", "&lt;").replace(">", "&gt;"))
                .append("</loc><priority>")
                .append(priority)
                .append("</priority></url>\n");
    }
}
