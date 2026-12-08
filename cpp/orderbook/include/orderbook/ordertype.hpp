#pragma once
#include "types.hpp"
#include <optional>
#include <variant>


enum class OrderType {
    Limit,
    Market, 
};

enum class Side {
    Buy,
    Sell
};

struct NewOrder {
    OrderID id;
    Side side; 
    OrderType orderType;
    std::optional<Price> price; 
    Quantity quantity;

    NewOrder(OrderID id, Side side, OrderType orderType, std::optional<Price> price, Quantity quantity) 
    : id(id), side(side), orderType(orderType), price(price), quantity(quantity)
    {
        if (quantity == 0) {
            throw std::invalid_argument("new order quantity must greater than 0");
        }
        if (orderType == OrderType::Limit && 
                (!price.has_value() || price.value() == 0)) {
            throw std::invalid_argument("price must greater than 0 for limit orders");
        }
    }
};

struct ModifyOrder {
    OrderID id;
    std::optional<Price> price; 
    std::optional<Quantity> quantity;

    ModifyOrder(OrderID id, std::optional<Price> price, std::optional<Quantity> quantity) 
    : id(id), price(price), quantity(quantity)
    {
        if (!quantity.has_value() && !price.has_value()) {
            throw std::invalid_argument("need price or/and quantity to be modified for modify orders");
        }
        if (price.has_value() && price.value() == 0) {
            throw std::invalid_argument("price has to be greater than 0 for modify orders");
        }
        if (quantity.has_value() && quantity.value() == 0) {
            throw std::invalid_argument("quantity has to be greater than 0 for modify orders");
        }
    }
};

struct CancelOrder {
    OrderID id;
};

using Request = std::variant<NewOrder, ModifyOrder, CancelOrder>;


struct Trade {
    OrderID makerOrderId;
    OrderID takerOrderId; // new order
    Price executionPrice;
    Quantity executionQuantity;

};
inline bool operator==(const Trade& a, const Trade& b) {
    return a.makerOrderId == b.makerOrderId &&
       a.takerOrderId == b.takerOrderId &&
       a.executionPrice == b.executionPrice &&
       a.executionQuantity == b.executionQuantity;
}