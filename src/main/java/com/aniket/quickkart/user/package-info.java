/**
 * User module — registration, authentication, profile, addresses.
 *
 * <p>Layers:
 * <ul>
 *   <li>{@code api}            – REST controllers and DTOs</li>
 *   <li>{@code application}    – Use cases and transaction boundaries</li>
 *   <li>{@code domain}         – User entity, value objects, business rules</li>
 *   <li>{@code infrastructure} – JPA repositories, Spring Security UserDetailsService</li>
 * </ul>
 */
package com.aniket.quickkart.user;
