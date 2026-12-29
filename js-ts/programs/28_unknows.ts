function getLength(value: unknown): number{
    if(typeof value === "string"){
        let result: string = value;
        return result.length;
    }else if(Array.isArray(value)){
        let result: any[] =  value;
        return result.length;
    }else{
        return 0;
    }
}

console.log(getLength("hello"));     
console.log(getLength([1, 2, 3])); 
console.log(getLength(25)); 