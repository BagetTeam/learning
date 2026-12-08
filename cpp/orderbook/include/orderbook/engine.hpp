#pragma once
#include "order.hpp"
#include "ordertype.hpp"
#include "types.hpp"
#include "orderbook.hpp"
#include <stdexcept>

// matching engine determines when an incoming order can execute against them.
class MatchingEngine {
public:
    MatchingEngine(OrderBook& book) : book_{book} {}

    void submit(Order order) {        
        OrderID id = order.getOrderId();
        Order* oldOrder = book_.getOrder(id);

        switch (order.getOrderType()) {
            case OrderType::Market:
                if (oldOrder) {
                    throw std::invalid_argument("Order already exists, cannot submit an existing order");
                }
                match(order);
                break;

            case OrderType::Limit:
                if (oldOrder) {
                    throw std::invalid_argument("Order already exists, cannot submit an existing order");
                }
                match(order);
                addOrderToBook(order);
                break;

            case (OrderType::Modify):
                if (!oldOrder) {
                    throw std::invalid_argument("Order does not exists, cannot modify it.");
                }
                if (oldOrder->getSide() != order.getSide()) {
                    throw std::invalid_argument("Modify orders only modify price or quantity");
                }
                fillModifyOrderPriceQuantity(order, *oldOrder);
                book_.removeOrder(id);
                match(order);
                addOrderToBook(order);
                break;

            case (OrderType::Cancel):
                if (!oldOrder) {
                    throw std::invalid_argument("Order does not exists, cannot cancel it.");
                }
                book_.removeOrder(id);
                break;

            default:
                break;
        }
    }

    void match(Order& taker) {
        while (taker.getQuantity() > 0) {
            Order* maker = (taker.getSide() == Side::Buy) ? book_.bestSellOrder() : book_.bestBidOrder();
            if (!maker || !crosses(taker, *maker)) break;

            Quantity fill = std::min(maker->getQuantity(), taker.getQuantity());
            trades_.push_back({ maker->getOrderId(),
                                taker.getOrderId(),
                                maker->getPrice(),
                                fill});

            taker.removeQuantity(fill);
            book_.updateOrderQuantity(maker->getOrderId(), fill);
        }
    }

    bool crosses(Order& taker, Order& maker) {
        if (taker.getOrderType() == OrderType::Market) return true;
        Price tprice = taker.getPrice();
        Price mprice = maker.getPrice();
        return (taker.getSide() == Side::Buy) ? tprice >= mprice : tprice <= mprice ;
    }

    void addOrderToBook(Order& taker) {
        if (taker.getQuantity() <= 0) return;
        if (taker.getOrderType() != OrderType::Limit &&
                taker.getOrderType() != OrderType::Modify) return;

        book_.addOrder(taker);
    }

    const std::vector<Trade>& getTrades() const { return trades_; }

    
private:
    OrderBook& book_;
    std::vector<Trade> trades_;

    void fillModifyOrderPriceQuantity(Order& newOrder, Order& oldOrder) {
        if (newOrder.hasPrice())
            newOrder.setPrice(oldOrder.getPrice());
        if (newOrder.hasQuantity())
            newOrder.setQuantity(oldOrder.getQuantity());
    }
};