package com.aniket.quickkart.common.exception;

/**
 * Thrown when a business rule is violated. Maps to HTTP 422.
 * Examples: insufficient inventory, invalid order state transition.
 */
public class BusinessRuleViolationException extends RuntimeException {

    public BusinessRuleViolationException(String message) {
        super(message);
    }
}
