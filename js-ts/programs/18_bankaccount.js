// class BankAccount{
//     #balance;

//     constructor(name, balance){
//         this.name = name;
//         this.#balance = balance;
//     }

//     get balance(){
//         return this.#balance
//     }

//     deposit(amount){
//         if(amount > 0){
//             this.#balance = this.#balance + amount;
//         }else{
//             console.log('Error: Amount must be positive');
//         }
//     }

//     withdraw(amount){
//         if(amount < 0){
//             console.log('Amount must be positive');
//             return;
//         }
//         if(amount > 0 && amount <= this.#balance){
//             this.#balance = this.#balance - amount;
//             return;
//         }else{
//             console.log('Error: Insufficient balance');
//         }
//     }
// }

// const acc = new BankAccount("Ravi", 1000);

// acc.deposit(500);
// console.log(acc.balance);
// acc.withdraw(2000);
// acc.withdraw
// acc.deposit(-100);
// acc.balance = 99999;

// console.log(acc.balance);


class BankAccount {
    #balance;

    constructor(name, balance) {
        this.name = name;
        this.#balance = balance;
    }

    get balance() {
        return this.#balance;
    }

    deposit(amount) {
        if (amount > 0) {
            this.#balance += amount;
        } else {
            console.log("Amount must be positive");
        }
    }
}

const acc = new BankAccount("Ravi", 1000);

// Extracting method
const dep = acc.deposit;

// Fix using bind()
const fixedDep = acc.deposit.bind(acc);

fixedDep(100);

console.log(acc.balance); // 1100