function last<T>(items: T[]): T | undefined {
    if (items.length) {
        return items[items.length - 1];
    } else {
        return undefined;
    }
}

console.log(last([80, 95, 70]));
console.log(last(["Ravi", "Sita"]));
console.log(last([]));

interface ApiResponse<T> {
    success: boolean,
    data: T,
};

interface ResponseData {
    name: string,
    marks: number[]
}

let res: ApiResponse<ResponseData> = { success: true, data: { name: "Ravi", marks: [80, 95] } };


console.log(res.data.name);
