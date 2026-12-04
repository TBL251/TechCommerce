package com.techcommerce.store;

import com.techcommerce.auth.UserPrincipal;
import com.techcommerce.catalog.ProductVariant;
import com.techcommerce.catalog.ProductVariantRepository;
import org.springframework.data.domain.Sort;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.security.core.annotation.AuthenticationPrincipal;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.util.List;
import java.util.Map;

@Controller
@RequestMapping("/admin/inventory")
public class AdminInventoryController {

    private final InventoryService inventoryService;
    private final StoreRepository storeRepository;
    private final ProductVariantRepository variantRepository;

    public AdminInventoryController(
            InventoryService inventoryService,
            StoreRepository storeRepository,
            ProductVariantRepository variantRepository
    ) {
        this.inventoryService = inventoryService;
        this.storeRepository = storeRepository;
        this.variantRepository = variantRepository;
    }

    @GetMapping
    public String list(
            @RequestParam(required = false) Long storeId,
            @AuthenticationPrincipal UserPrincipal currentUser,
            Model model
    ) {
        List<Store> stores = storeRepository.findByActiveTrueOrderByIdAsc();
        Long effectiveStoreId = storeId;

        if (currentUser != null && "STAFF".equalsIgnoreCase(currentUser.getRole())) {
            effectiveStoreId = currentUser.getStoreId();
        } else if (effectiveStoreId == null && !stores.isEmpty()) {
            effectiveStoreId = stores.get(0).getId();
        }

        Store selectedStore = effectiveStoreId != null
                ? storeRepository.findById(effectiveStoreId).orElse(null)
                : null;
        List<ProductVariant> variants = variantRepository.findAll(Sort.by(Sort.Direction.ASC, "id"));
        Map<Long, Integer> stockMap = inventoryService.getStockByVariantForStore(effectiveStoreId);

        model.addAttribute("stores", stores);
        model.addAttribute("selectedStore", selectedStore);
        model.addAttribute("variants", variants);
        model.addAttribute("stockMap", stockMap);
        return "admin/inventory/list";
    }

    @PostMapping("/update")
    public String updateStock(
            @RequestParam Long storeId,
            @RequestParam Long variantId,
            @RequestParam int quantity,
            @AuthenticationPrincipal UserPrincipal currentUser,
            RedirectAttributes redirectAttributes
    ) {
        try {
            StoreInventory updated = inventoryService.updateStock(currentUser, storeId, variantId, quantity);
            redirectAttributes.addFlashAttribute("message",
                    "Đã cập nhật tồn kho SKU " + updated.getVariant().getSku()
                            + " tại " + updated.getStore().getCode() + ": " + updated.getQuantity() + " máy.");
        } catch (AccessDeniedException ex) {
            throw ex;
        } catch (IllegalArgumentException ex) {
            redirectAttributes.addFlashAttribute("error", ex.getMessage());
        }
        return "redirect:/admin/inventory?storeId=" + storeId;
    }
}
