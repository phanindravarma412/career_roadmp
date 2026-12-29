type PaymentStatus = "paid" | "pending" | "failed";

function paymentMessage(status: PaymentStatus): string {
    switch(status){
        case "paid":
            return "Payment Received";
        case "pending":
            return "Waiting for payment";
        case "failed":
            return "Payment failed, try again";
        default:
            return "Not a valid"
    }
}

console.log(paymentMessage("paid"));
console.log(paymentMessage("pending"));
console.log(paymentMessage("failed"));
// console.log(paymentMessage("payed"));