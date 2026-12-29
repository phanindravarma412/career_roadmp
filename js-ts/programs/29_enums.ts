enum OrderStatus{
    Placed = "PLACED",
    Shipped = "SHIPPED",
    Delivered = "DELIVERED",
}

function nextStatus(currentStatus: OrderStatus): OrderStatus{
    switch(currentStatus){
        case OrderStatus.Placed:
            return OrderStatus.Shipped;
        case OrderStatus.Shipped:
            return OrderStatus.Delivered;
        case OrderStatus.Delivered:
            return OrderStatus.Delivered;
    }
}

console.log(nextStatus(OrderStatus.Placed));
console.log(nextStatus("PLACED"));