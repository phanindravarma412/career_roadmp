async function getTotal(ids) {
  let total = 0;

  ids.forEach(async (id) => {
    const price = await Math.random();
    total += price;
  });

  return total;
}

console.log(getTotal([1,2,3]));