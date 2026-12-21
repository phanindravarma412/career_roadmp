function once(fn){
    let called = false;
    let result;

    return function(){
        if(!called){
            result = fn();
            called = true;
        }
        return result;
    }
}

const init = once(() => {
    console.log("Init");
    return 42;
});

console.log(init());
console.log(init());
console.log(init());