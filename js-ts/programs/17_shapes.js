export class Shape{
    area(){
        throw new Error('area() not implemented');
    }
}

export class Circle extends Shape{
    constructor(radius){
        super();
        this.radius = radius;
    }

    area(){
        return Math.PI * this.radius * this.radius;
    }
}

export class Rectangle extends Shape{
    constructor(length, width){
        super();
        this.length = length;
        this.width = width;
    }

    area(){
        return (this.length * this.width).toFixed(2);
    }
}

const shapes = [new Circle(7), new Rectangle(4, 5)];
for (const s of shapes) {
  console.log(s.area());
}