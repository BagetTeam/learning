#pragma once

#include <cstddef>
#include <stdexcept>
#include <optional>
#include "ordertype.hpp"
#include "types.hpp"


class Order {
    public: 
        Order(OrderID orderId, Side side, OrderType orderType, std::optional<Price> price, std::optional<Quantity> quantity)
            : orderId_{orderId}
            , side_{side}
            , orderType_{orderType}
            , price_{price.value_or(0)}
            , quantity_{quantity.value_or(0)}
        {
            if (orderType == OrderType::Market || orderType == OrderType::Limit) {
                if (!quantity.has_value() || quantity.value() == 0) {
                    throw std::invalid_argument("quantity must greater than 0 for market or limit orders");
                }

                if (!price.has_value()) {
                    throw std::invalid_argument("limit or market orders need to have a price with it");
                }
            }
            else if (orderType == OrderType::Modify) {
                if (!quantity.has_value() && !price.has_value()) {
                    throw std::invalid_argument("need price or/and quantity to be modified");
                }
            }
        }
        
        // for filling up info on Modify orders - fillModifyOrderPriceQuantity()
        void setPrice(Price price) { price_ = price; }
        void setQuantity(Quantity qt) { quantity_ = qt; }

        void removeQuantity(Quantity remove) {
            quantity_ -= remove;
        }

        OrderID getOrderId() const { return orderId_; }
        Quantity getQuantity() const { return quantity_; }
        Price getPrice() const { return price_; }
        Side getSide() const { return side_; }
        OrderType getOrderType() const { return orderType_; }

    private:
        OrderID orderId_;
        Side side_;
        OrderType orderType_;
        Price price_;
        Quantity quantity_;
};
