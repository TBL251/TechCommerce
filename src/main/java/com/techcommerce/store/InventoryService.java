package com.techcommerce.store;

import com.techcommerce.auth.UserPrincipal;
import com.techcommerce.catalog.ProductVariant;
import com.techcommerce.catalog.ProductVariantRepository;
import com.techcommerce.common.event.DomainEvents;
import org.springframework.context.ApplicationEventPublisher;
import org.springframework.security.access.AccessDeniedException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;

import java.time.Instant;
import java.util.LinkedHashMap;
import java.util.List;
import java.util.Map;

@Service
public class InventoryService {

    private final StoreInventoryRepository inventoryRepository;
    private final StoreRepository storeRepository;
    private final ProductVariantRepository variantRepository;
    private final ApplicationEventPublisher eventPublisher;

    public InventoryService(
            StoreInventoryRepository inventoryRepository,
            StoreRepository storeRepository,
            ProductVariantRepository variantRepository,
            ApplicationEventPublisher eventPublisher
    ) {
        this.inventoryRepository = inventoryRepository;
        this.storeRepository = storeRepository;
        this.variantRepository = variantRepository;
        this.eventPublisher = eventPublisher;
    }

    /**
     * Cập nhật số lượng tồn kho tại một chi nhánh.
     * - ADMIN: được phép cập nhật mọi chi nhánh.
     * - STAFF: chỉ được phép cập nhật đúng chi nhánh currentUser.getStoreId() (ngược lại ném AccessDeniedException -> 403).
     * - Khi quantity chuyển từ 0 lên > 0: phát sự kiện StockRestockedEvent(storeId, variantId, newQuantity).
     */
    @Transactional
    public StoreInventory updateStock(UserPrincipal actor, Long storeId, Long variantId, int newQuantity) {
        if (newQuantity < 0) {
            throw new IllegalArgumentException("Số lượng tồn kho không được nhỏ hơn 0.");
        }
        enforceBranchPermission(actor, storeId);

        Store store = storeRepository.findById(storeId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy chi nhánh #" + storeId));
        ProductVariant variant = variantRepository.findById(variantId)
                .orElseThrow(() -> new IllegalArgumentException("Không tìm thấy biến thể SKU #" + variantId));

        StoreInventory inventory = inventoryRepository.findByStoreIdAndVariantId(storeId, variantId)
                .orElseGet(() -> {
                    StoreInventory si = new StoreInventory();
                    si.setStore(store);
                    si.setVariant(variant);
                    si.setQuantity(0);
                    return si;
                });

        int oldQuantity = inventory.getQuantity();
        inventory.setQuantity(newQuantity);
        inventory.setUpdatedAt(Instant.now());
        StoreInventory saved = inventoryRepository.save(inventory);

        if (oldQuantity == 0 && newQuantity > 0) {
            eventPublisher.publishEvent(new DomainEvents.StockRestockedEvent(storeId, variantId, newQuantity));
        }
        return saved;
    }

    public void enforceBranchPermission(UserPrincipal actor, Long targetStoreId) {
        if (actor == null) {
            throw new AccessDeniedException("Vui lòng đăng nhập.");
        }
        if ("ADMIN".equalsIgnoreCase(actor.getRole())) {
            return;
        }
        if ("STAFF".equalsIgnoreCase(actor.getRole())) {
            if (actor.getStoreId() == null || !actor.getStoreId().equals(targetStoreId)) {
                throw new AccessDeniedException("Nhân viên chi nhánh chỉ được phép cập nhật tồn kho của chi nhánh mình phụ trách.");
            }
            return;
        }
        throw new AccessDeniedException("Bạn không có quyền quản trị tồn kho.");
    }

    @Transactional(readOnly = true)
    public int getQuantity(Long storeId, Long variantId) {
        if (storeId == null || variantId == null) {
            return 0;
        }
        return inventoryRepository.findByStoreIdAndVariantId(storeId, variantId)
                .map(StoreInventory::getQuantity)
                .orElse(0);
    }

    @Transactional(readOnly = true)
    public int getTotalChainQuantity(Long variantId) {
        if (variantId == null) {
            return 0;
        }
        return inventoryRepository.sumActiveStoresQuantityByVariantId(variantId);
    }

    /**
     * Trả về bản đồ Store -> Số lượng tồn kho của biến thể SKU tại tất cả chi nhánh đang hoạt động.
     */
    @Transactional(readOnly = true)
    public Map<Store, Integer> getBranchStockMap(Long variantId) {
        List<Store> activeStores = storeRepository.findByActiveTrueOrderByIdAsc();
        List<StoreInventory> records = variantId != null
                ? inventoryRepository.findByVariantIdOrderByStoreIdAsc(variantId)
                : List.of();

        Map<Long, Integer> qtyByStoreId = new LinkedHashMap<>();
        for (StoreInventory si : records) {
            qtyByStoreId.put(si.getStore().getId(), si.getQuantity());
        }

        Map<Store, Integer> result = new LinkedHashMap<>();
        for (Store store : activeStores) {
            result.put(store, qtyByStoreId.getOrDefault(store.getId(), 0));
        }
        return result;
    }

    @Transactional(readOnly = true)
    public Map<Long, Integer> getStockByVariantForStore(Long storeId) {
        Map<Long, Integer> map = new LinkedHashMap<>();
        if (storeId == null) {
            return map;
        }
        for (StoreInventory si : inventoryRepository.findByStoreIdOrderByVariantIdAsc(storeId)) {
            map.put(si.getVariant().getId(), si.getQuantity());
        }
        return map;
    }
}
