package com.shopkart.catalog;
import org.springframework.web.bind.annotation.*;
import java.math.BigDecimal;
import java.util.List;
@RestController @RequestMapping("/api/products") @CrossOrigin(origins = "*") // Demo only; restrict before production.
public class ProductController {
 private final List<Product> products = List.of(
  new Product(1,"Wireless headphones","Electronics",new BigDecimal("2499"),new BigDecimal("4999"),"4.3","BESTSELLER","https://images.unsplash.com/photo-1505740420928-5e560c06d30e?w=700","Wireless over-ear headphones for music, calls and travel."),
  new Product(2,"Smart fitness watch","Electronics",new BigDecimal("3299"),new BigDecimal("5999"),"4.1","DEAL","https://images.unsplash.com/photo-1523275335684-37898b6baf30?w=700","A smartwatch for everyday activity tracking."),
  new Product(3,"Everyday running shoes","Fashion",new BigDecimal("1899"),new BigDecimal("3499"),"4.2","POPULAR","https://images.unsplash.com/photo-1542291026-7eec264c27ff?w=700","Lightweight shoes designed for everyday comfort."),
  new Product(4,"Minimal travel backpack","Fashion",new BigDecimal("1299"),new BigDecimal("2199"),"4.0","","https://images.unsplash.com/photo-1553062407-98eeb64c6a62?w=700","A practical backpack for commuting and short trips."),
  new Product(5,"Modern desk lamp","Home",new BigDecimal("999"),new BigDecimal("1599"),"4.4","DEAL","https://images.unsplash.com/photo-1507473885765-e6ed057f782c?w=700","A clean modern lamp for your desk."),
  new Product(6,"Kitchen cookware","Home",new BigDecimal("2199"),new BigDecimal("3299"),"4.2","","https://images.unsplash.com/photo-1556911220-bff31c812dba?w=700","Useful cookware for everyday home cooking.")
 );
 @GetMapping public List<Product> all(@RequestParam(required=false) String category,@RequestParam(required=false) String q) {
  return products.stream().filter(p -> category==null || p.category().equalsIgnoreCase(category))
   .filter(p -> q==null || p.name().toLowerCase().contains(q.toLowerCase()) || p.description().toLowerCase().contains(q.toLowerCase())).toList();
 }
 @GetMapping("/{id}") public Product byId(@PathVariable long id) {
  return products.stream().filter(p -> p.id()==id).findFirst().orElseThrow(() -> new ProductNotFoundException(id));
 }
 @GetMapping("/health") public String health() { return "catalog-service is UP"; }
}
