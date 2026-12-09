function filterEven(arr){
    const evenArr = arr.filter((num) => num%2 === 0);
    return evenArr;
}

const result = filterEven([1, 2, 3, 4, 5, 6]);
console.log(result);