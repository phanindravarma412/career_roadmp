// function fetchUsers(){
//     return new Promise((resolve, reject) => {
//         setTimeout(() => {
//             const users = [
//                 { id: 1, name: "Ravi" },
//                 { id: 2, name: "Sita" }
//             ];
//             resolve(users);
//         }, 1000)
//     })
// }

// const result = await fetchUsers();
// console.log(result);

function fetchUsers() {
  return new Promise((resolve, reject) => {
    const success = Math.random() >= 0.5;
    if (success) {
      const users = [
        { id: 1, name: "Ravi" },
        { id: 2, name: "Sita" },
      ];
      resolve(users);
    } else {
      reject(new Error("Network Error"));
    }
  }, 1000);
}

async function main(){
    try{
        const result = await fetchUsers();
        console.log(result);
    }catch(error){
        console.log(`Failed: ${error.message}`);
    }
}

main();