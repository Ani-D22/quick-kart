package com.aniket.quickkart.common.config;

import org.springframework.amqp.core.*;
import org.springframework.amqp.support.converter.MessageConverter;
import org.springframework.amqp.support.converter.SimpleMessageConverter;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;

/**
 * RabbitMQ topology — one topic exchange, module-scoped queues, dead-letter queues.
 *
 * <p>Exchange: {@code quickkart.events}
 * <p>Routing key pattern: {@code <module>.<event>}  e.g. {@code order.created}
 *
 * <p>Note: Spring Boot's {@code RabbitAutoConfiguration} automatically configures
 * {@code RabbitTemplate} and listener container factories, wiring this
 * {@link #messageConverter()} bean into both.
 */
@Configuration
public class RabbitMQConfig {

    public static final String EXCHANGE = "quickkart.events";
    public static final String DLX      = "quickkart.events.dlx";

    // ─── Queue names ───────────────────────────────────────────────
    public static final String QUEUE_ORDER        = "order.events";
    public static final String QUEUE_PAYMENT      = "payment.events";
    public static final String QUEUE_INVENTORY    = "inventory.events";
    public static final String QUEUE_NOTIFICATION = "notification.events";
    public static final String QUEUE_DELIVERY     = "delivery.events";

    // ─── Dead-letter queue names ────────────────────────────────────
    public static final String DLQ_ORDER        = "order.events.dlq";
    public static final String DLQ_PAYMENT      = "payment.events.dlq";
    public static final String DLQ_INVENTORY    = "inventory.events.dlq";
    public static final String DLQ_NOTIFICATION = "notification.events.dlq";
    public static final String DLQ_DELIVERY     = "delivery.events.dlq";

    // ─── Exchanges ─────────────────────────────────────────────────
    @Bean TopicExchange mainExchange()           { return ExchangeBuilder.topicExchange(EXCHANGE).durable(true).build(); }
    @Bean TopicExchange deadLetterExchange()     { return ExchangeBuilder.topicExchange(DLX).durable(true).build(); }

    // ─── Main queues (with DLX configured) ─────────────────────────
    private Queue durableQueue(String name) {
        return QueueBuilder.durable(name)
                .withArgument("x-dead-letter-exchange", DLX)
                .withArgument("x-dead-letter-routing-key", name + ".dead")
                .build();
    }

    @Bean Queue orderQueue()        { return durableQueue(QUEUE_ORDER); }
    @Bean Queue paymentQueue()      { return durableQueue(QUEUE_PAYMENT); }
    @Bean Queue inventoryQueue()    { return durableQueue(QUEUE_INVENTORY); }
    @Bean Queue notificationQueue() { return durableQueue(QUEUE_NOTIFICATION); }
    @Bean Queue deliveryQueue()     { return durableQueue(QUEUE_DELIVERY); }

    // ─── Dead-letter queues ─────────────────────────────────────────
    @Bean Queue dlqOrder()          { return QueueBuilder.durable(DLQ_ORDER).build(); }
    @Bean Queue dlqPayment()        { return QueueBuilder.durable(DLQ_PAYMENT).build(); }
    @Bean Queue dlqInventory()      { return QueueBuilder.durable(DLQ_INVENTORY).build(); }
    @Bean Queue dlqNotification()   { return QueueBuilder.durable(DLQ_NOTIFICATION).build(); }
    @Bean Queue dlqDelivery()       { return QueueBuilder.durable(DLQ_DELIVERY).build(); }

    // ─── Bindings (routing key patterns) ───────────────────────────
    @Bean Binding orderBinding()        { return BindingBuilder.bind(orderQueue()).to(mainExchange()).with("order.#"); }
    @Bean Binding paymentBinding()      { return BindingBuilder.bind(paymentQueue()).to(mainExchange()).with("payment.#"); }
    @Bean Binding inventoryBinding()    { return BindingBuilder.bind(inventoryQueue()).to(mainExchange()).with("inventory.#"); }
    @Bean Binding notificationBinding() { return BindingBuilder.bind(notificationQueue()).to(mainExchange()).with("notification.#"); }
    @Bean Binding deliveryBinding()     { return BindingBuilder.bind(deliveryQueue()).to(mainExchange()).with("delivery.#"); }

    // ─── Message Converter ──────────────────────────────────────────
    // Uses SimpleMessageConverter: the built-in, native Spring AMQP converter.
    // Handles Strings (JSON payloads), byte arrays, and serializable messages.
    // Auto-wired by Spring Boot into RabbitTemplate and container factories.
    @Bean
    public MessageConverter messageConverter() {
        return new SimpleMessageConverter();
    }
}
