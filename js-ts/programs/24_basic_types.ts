function totalMarks(marks: number[]): number {
    let total: number = 0;
    for (const mark of marks){
        total += mark;
    }
    return total;
}

console.log(totalMarks([80, 95, 70]));       
console.log(totalMarks([80, 95, 70, 60, 90])); 
