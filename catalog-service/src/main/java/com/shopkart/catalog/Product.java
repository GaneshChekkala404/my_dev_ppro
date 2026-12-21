package com.shopkart.catalog;
import java.math.BigDecimal;
public record Product(long id, String name, String category, BigDecimal price, BigDecimal originalPrice, String rating, String badge, String imageUrl, String description) {}
