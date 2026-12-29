interface Contact {
  id: number;
  name: string;
  phone?: string;
}

function updateContact(
  contact: Contact,
  changes: Partial<Omit<Contact, "id">>
): Contact {
  return { ...contact, ...changes };
}

const ravi: Contact = { id: 1, name: "Ravi", phone: "98480" };

console.log(updateContact(ravi, { phone: "90000" }));
// { id: 1, name: 'Ravi', phone: '90000' }

console.log(updateContact(ravi, { id: 5 }));   // tsc error