const prices = { tea: 15, coffee: 30, samosa: 20 };

type Item = keyof typeof prices;

function totalPrice(item: Item, quantity: number): number{
    return prices[item] * quantity;
}

console.log(totalPrice("tea", 2));
console.log(totalPrice("samosa", 3));

console.log(totalPrice("juice", 1));
