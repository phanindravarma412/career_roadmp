function groupNames(arr){

    return arr.reduce((acc, userName) => {
        console.log(`Internation - ${JSON.stringify(acc, null, 2)} and ${userName}`);
        const firstLetter = userName[0];
        if(!acc[firstLetter]){
            acc[firstLetter] = [];
        }
        acc[firstLetter].push(userName);

        return acc;
    }, {})
}

console.log(groupNames(["Ravi", "Rahul", "Anil", "Arjun", "Sita"]));



const orders = [
  { id: 1, amount: 500, status: "PAID" },
  { id: 2, amount: 200, status: "PENDING" },
  { id: 3, amount: 300, status: "PAID" },
];

const paidAmount = orders.filter(order => order.status === "PAID").reduce((sum, order) => sum + order.amount, 0);