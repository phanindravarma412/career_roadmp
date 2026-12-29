function fakeApi(status, duration, result) {
  return new Promise((resolve, reject) => {
    setTimeout(() => {
      if (status) {
        resolve(`Success: ${result}`);
      } else {
        reject(new Error(`Failed: ${result}`));
      }
    }, duration);
  });
}

async function main() {
  const startTime = Date.now();

  const promise1 = fakeApi(true, 1000, "Result 1");
  const promise2 = fakeApi(true, 2000, "Result 2");
  const promise3 = fakeApi(true, 3000, "Result 3");

  try {
    const results = await Promise.all([
      promise1,
      promise2,
      promise3
    ]);

    console.log(results);
  } catch (error) {
    console.log(error.message);
  } finally {
    const totalTime = (Date.now() - startTime) / 1000;
    console.log(`Done in ${totalTime.toFixed(1)}s`);
  }
}

main();

async function main1() {
  const startTime = Date.now();

  const promise1 = fakeApi(true, 1000, "Result 1");
  const promise2 = fakeApi(false, 2000, "Result 2");
  const promise3 = fakeApi(true, 3000, "Result 3");

  const results = await Promise.allSettled([
    promise1,
    promise2,
    promise3
  ]);

  results.forEach((result, index) => {
    if (result.status === "fulfilled") {
      console.log(`Call ${index + 1}:`, {
        status: result.status,
        value: result.value
      });
    } else {
      console.log(`Call ${index + 1}:`, {
        status: result.status,
        reason: result.reason.message
      });
    }
  });

  const totalTime = (Date.now() - startTime) / 1000;
  console.log(`Done in ${totalTime.toFixed(1)}s`);
}

main1();