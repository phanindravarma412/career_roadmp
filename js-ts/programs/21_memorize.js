function memoize(fn) {
  
  let called = false;
    let result;

    return function(n){
        if(!called){
            result = fn(n);
            called = true;
        }
        console.log(result);
    }
}

const fast = memoize((n) => {
  console.log("Computing");
  return n * n;
});

fast(4);
fast(4);
