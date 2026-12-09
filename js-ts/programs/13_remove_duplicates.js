function removeDuplicates(arr){
    const newSet = new Set([...arr]);
   
    return newSet;
}

const result = removeDuplicates([1, 2, 2, 3, 1, 4]);
console.log([...result]);
