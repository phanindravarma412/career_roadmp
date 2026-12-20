class Contact{
    constructor(name, phoneNumber, email){
        this.name = name;
        this.phoneNumber = phoneNumber;
        this.email = email;
    }

    toJson(){
        return {
            name: this.name,
            phoneNumber: this.phoneNumber,
            email: this.email
        }
    }

    static fromJSON(obj){
        return new Contact(obj.name, obj.phoneNumber, obj.email);
    }
}

const contact = new Contact("Ravi", "9876543210", "ravi@mail.com");

console.log(contact.toJson());

const contact2 = Contact.fromJSON({ name: "Sita", phoneNumber: "9123456780", email: "sita@mail.com" });
console.log(contact2);