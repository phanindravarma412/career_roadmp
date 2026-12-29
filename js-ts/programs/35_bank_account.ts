interface Account {
  deposit(amount: number): void;
}

class BankAccount implements Account{
    readonly name: string;
    #balance: number

    constructor(name: string, balance: number){
        this.name = name;
        this.#balance = balance;
    }

    get balance(): number{
        return this.#balance;
    }

    deposit(amount: number): void{
        if(amount > 0){
            this.#balance += amount;
        }else{
            console.log('Error: Amount must be positive');
        }
    }

    withdraw(amount: number): void{
        if(amount <= 0){
            console.log('Error: Amount must be positive');
            return;
        }
        if(amount > 0 && amount <= this.#balance){
            this.#balance = this.#balance - amount;
            return;
        }else{
            console.log('Error: Insufficient balance');
        }
    }
}

const acc = new BankAccount("Ravi", 1000);

acc.deposit(500);
console.log(acc.balance);
acc.withdraw(2000);
acc.withdraw
acc.deposit(-100);

console.log(acc.balance);