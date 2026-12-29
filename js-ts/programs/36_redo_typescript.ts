let a: number = 4;
let b: number = 8;
[a,b] = [b,a];

function wordCount(input: string): Map<string, number>{
    const inputList: string[] = input.split(" ");
    const resultMap = new Map<string, number>();
    if(inputList.length !== 0){
        for(let i=0; i<inputList.length; i++){
            const word:string = inputList[i]!;
            if(resultMap.has(word)){
                resultMap.set(word,  (resultMap.get(word) ?? 0) + 1)
            }else{
                resultMap.set(word, 1);
            }
        }
    }
    return resultMap;
}

function removeDuplicates(arr: number[]): Set<number>{
    const newSet = new Set<number>([...arr]);
    return newSet;
}

function filterEven(arr: number[]): number[]{
    const newArr = arr.filter((num: number) => num%2 == 0);
    return newArr;
}
function groupNames(arr: string[]): Record<string, string[]> {
    return arr.reduce<Record<string, string[]>>((acc, userName) => {
        const firstLetter = userName[0];

        if (firstLetter === undefined) {
            return acc;
        }

        if (!acc[firstLetter]) {
            acc[firstLetter] = [];
        }

        acc[firstLetter].push(userName);

        return acc;
    }, {});
}

console.log(groupNames(["Ravi", "Rahul", "Anil", "Arjun", "Sita"]));