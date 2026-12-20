class Contact{
    constructor(name, phone, email){
        this.name = name;
        this.phone = phone;
        this.email = email;
    }

    toJSON(){
        return {
            name: this.name,
            phone: this.phone,
            email: this.email
        }
    }

    static fromJSON(obj){
        return new Contact(obj.name, obj.phone, obj.email);
    }
}

const contact = new Contact("Ravi", "9876543210", "ravi@mail.com");

console.log(contact.toJSON());

const contact2 = Contact.fromJSON({ name: "Sita", phone: "9123456780", email: "sita@mail.com" });
console.log(contact2);