package com.techcommerce.commerce;

import java.io.Serializable;

/** One cart line: a product and, when it is sold in variants, the chosen variant. */
public record CartKey(Long productId, Long variantId) implements Serializable {
}
