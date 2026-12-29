function readAge(json: string): number {
  const data = JSON.parse(json);
  return data.age;
}

const age = readAge('{"age": "twenty"}');
console.log(age.toFixed(1));