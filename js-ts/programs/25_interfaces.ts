
interface Student {
    name: string,
    marks?: number[]
}

function describeStudent(student: Student): string {
    let total: number = 0;
    if (student.marks) {
        for (const mark of student.marks) {
            total += mark;
        }
    }
    return student.marks ? `${student.name} scored ${total}` : `${student.name} has no marks yet`;
}

console.log(describeStudent({ name: "Ravi", marks: [80, 95, 70] }));

console.log(describeStudent({ name: "Sita" }));