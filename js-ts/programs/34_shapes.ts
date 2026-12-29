export abstract class Shape{
    area(): number{
        throw new Error('area() not implemented');
    }
}

export class Circle extends Shape{
    radius: number;

    constructor(radius:number){
        super();
        this.radius = radius;
    }

    area(): number{
        return Math.PI * this.radius * this.radius;
    }
}

export class Rectangle extends Shape{
    length: number;
    width: number;

    constructor(length: number, width: number){
        super();
        this.length = length;
        this.width = width;
    }

    area(): number{
        return this.length * this.width;
    }
}

const shapes: Shape[] = [new Circle(7), new Rectangle(4, 5)];
for (const s of shapes) {
  console.log(`${s.constructor.name} area: ${s.area().toFixed(2)}`)
}