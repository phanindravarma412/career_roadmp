function groupNames(arr){
    const resultMap = new Map();
    for(let i=0; i<arr.length; i++){
        if(resultMap.has(arr[i][0])){
            resultMap.set(arr[i][0], [...resultMap.get(arr[i][0]), arr[i]]);
        }else{
            resultMap.set(arr[i][0], [arr[i]]);
        }
    }

    console.log(resultMap);
}

groupNames(["Ravi", "Rahul", "Anil", "Arjun", "Sita"]);



const orders = [
  { id: 1, amount: 500, status: "PAID" },
  { id: 2, amount: 200, status: "PENDING" },
  { id: 3, amount: 300, status: "PAID" },
];

const paidAmount = orders.filter(order => order.status === "PAID").reduce((sum, order) => sum + order.amount, 0);