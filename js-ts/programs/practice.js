
function getPaidTotals(orders){
    const filteredOrders = orders.filter((order) => order.status === "PAID");

    const totals = filteredOrders.reduce((acc, order) => {
        if(acc[order.customer]){
            acc[order.customer] += order.amount;
        }else{
            acc[order.customer] = order.amount;
        }

        return acc;
    }, {})

   const sorted =  Object.entries(totals).sort((a, b) => b[1] - a[1]);
   let result = [];

   for(let i=0 ; i<sorted.length; i++){
    let object = {customer: sorted[i][0], total: sorted[i][1]}
    result.push(object);
   }
   return result;
}


const orders = [
  { customer: "Asha", amount: 500, status: "PAID" },
  { customer: "Ravi", amount: 200, status: "PAID" },
  { customer: "Asha", amount: 300, status: "CANCELLED" },
  { customer: "Ravi", amount: 700, status: "PAID" },
  { customer: "Sita", amount: 400, status: "PAID" },
];

console.log(getPaidTotals(orders));
