function formatPrice(price: number | string): number | string {
    if (typeof price === "number") {
        return `Rs ${price.toFixed(2)}`;
    } else {
        return price.toLocaleUpperCase();
    }
}

console.log(formatPrice(499));
console.log(formatPrice("free"));

interface Dog {
    name: string,
    breed: string,
}

interface Bird {
    name: string,
    wingSpan: number,
}

interface Fish {
  name: string;
  waterType: string;
}

function describePet(pet: Dog | Bird | Fish): string {
    if ("breed" in pet) {
        return `${pet.name} is a ${pet.breed}`;
    } else if("wingSpan" in pet) {
        return `${pet.name} has a ${pet.wingSpan} cm wingspan`;
    }else{
        return `${pet.name} swims in ${pet.waterType}`;
    }
}

console.log(describePet({ name: "Bruno", breed: "Labrador" }));

console.log(describePet({ name: "Mithu", wingSpan: 20 }));