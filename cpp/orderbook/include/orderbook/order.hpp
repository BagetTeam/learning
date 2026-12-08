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
            , price_{price}
            , quantity_{quantity}
        {
            if (orderType == OrderType::Market) {
                if (!quantity.has_value() || quantity.value() == 0) {
                    throw std::invalid_argument("quantity must greater than 0 for market orders");
                }
            }
            else if (orderType == OrderType::Limit) {
                if (!quantity.has_value() || quantity.value() == 0) {
                    throw std::invalid_argument("quantity must greater than 0 for limit orders");
                }

                if (!price.has_value() || price.value() == 0) {
                    throw std::invalid_argument("price must greater than 0 for limit orders");
                }
            }
            else if (orderType == OrderType::Modify) {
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
        }
        
        bool hasPrice() const { return price_.has_value(); }
        bool hasQuantity() const { return quantity_.has_value(); }

        // for filling up info on Modify orders - fillModifyOrderPriceQuantity()
        void setPrice(Price price) { price_ = price; }
        void setQuantity(Quantity qt) { quantity_ = qt; }
        void removeQuantity(Quantity remove) { *quantity_ -= remove; }

        OrderID getOrderId() const { return orderId_; }
        Quantity getQuantity() const { return quantity_.value(); }
        Price getPrice() const { return price_.value(); }
        Side getSide() const { return side_; }
        OrderType getOrderType() const { return orderType_; }

    private:
        OrderID orderId_;
        Side side_;
        OrderType orderType_;
        std::optional<Price> price_;
        std::optional<Quantity> quantity_;
};
