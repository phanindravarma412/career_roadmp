function removeDuplicates(arr){
    const newSet = new Set([...arr]);
    console.log(newSet);
}

removeDuplicates([1, 2, 2, 3, 1, 4]);