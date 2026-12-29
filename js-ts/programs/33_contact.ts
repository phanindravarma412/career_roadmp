interface ContactData{
    name:string,
    phone: string, 
    email: string,
}

class Contact{
    readonly name: string;
    phone: string;
    email: string;

    constructor(name: string, phone: string, email: string){
        this.name = name;
        this.phone = phone;
        this.email = email;
    }

    toJSON(): ContactData{
        return {
            name: this.name,
            phone: this.phone,
            email: this.email
        }
    }

    static fromJSON(obj: ContactData): Contact{
        return new Contact(obj.name, obj.phone, obj.email);
    }
}

const contact1 = new Contact("Ravi", "9876543210", "ravi@mail.com");
console.log(contact1.toJSON());
console.log(JSON.stringify(contact1));

const contact2 = Contact.fromJSON({
  name: "Sita",
  phone: "9123456780",
  email: "sita@mail.com",
});
console.log(contact2);
console.log(contact2 instanceof Contact);