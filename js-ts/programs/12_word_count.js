
function wordCount(input){
    const inputList = input.split(" ");
    const resultMap = new Map();
    for(let i=0; i<inputList.length; i++){
        if(resultMap.has(inputList[i])){
            resultMap.set(inputList[i], resultMap.get(inputList[i])+1)
        }else{
            resultMap.set(inputList[i], 1);
        }
    }

   return resultMap;
}


const result = wordCount("the cat and the hat");

console.log(result);