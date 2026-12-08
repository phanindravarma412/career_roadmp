function filterEven(arr){
    const evenArr = arr.filter((num) => num%2 == 0);
    console.log(evenArr);
}

filterEven([1, 2, 3, 4, 5, 6]);