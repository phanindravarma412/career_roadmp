function makeCounter(){
    let count = 0;

    return {
        increment(){
            count++;
        },

        decrement(){
            count--;
        },

        value(){
            return count;
        }
    }
}

const c = makeCounter();

c.increment();
c.increment();
c.decrement();
console.log(c.value());

const d = makeCounter()
console.log(d.value());