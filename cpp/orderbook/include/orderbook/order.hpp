#pragma once

#include <cstddef>
#include <stdexcept>
#include <optional>
#include "ordertype.hpp"
#include "types.hpp"


class Order {
    public: 
        Order(OrderID orderId, Side side, OrderType orderType, std::optional<Price> price, Quantity quantity)
            : orderId_{orderId}
            , side_{side}
            , orderType_{orderType}
            , price_{price}
            , originalQuantity_{quantity}
        {}
        
        explicit Order(const NewOrder& req)
        : Order(req.id, req.side, req.orderType, req.price, req.quantity) {}


        bool hasPrice() const { return price_.has_value(); }

        // for filling up info on Modify orders - fillModifyOrderPriceQuantity()
        void setPrice(Price price) { price_ = price; }
        void setQuantity(Quantity qt) { originalQuantity_ = qt; }
        void fill(Quantity filled) { filledQuantity_ += filled; }

        OrderID getOrderId() const { return orderId_; }
        Quantity getOriginalQuantity() const { return originalQuantity_; }
        Quantity getFilledQuantity() const { return filledQuantity_; }
        Quantity getQuantity() const { return originalQuantity_ - filledQuantity_; }
        Price getPrice() const { return price_.value(); }
        Side getSide() const { return side_; }
        OrderType getOrderType() const { return orderType_; }

    private:
        OrderID orderId_;
        Side side_;
        OrderType orderType_;
        std::optional<Price> price_;
        Quantity originalQuantity_;
        Quantity filledQuantity_ = 0;
};
