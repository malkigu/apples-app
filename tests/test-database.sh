
#!/bin/sh

set -eu

CONTAINER="apples-mongodb"

echo "Testing MongoDB inventory..."

docker exec "$CONTAINER" mongosh applesdb --quiet --eval '
const items = db.inventory.find().toArray();

if (items.length !== 4) {
    print("FAIL: Expected 4 inventory items, got " + items.length);
    quit(1);
}

const expected = [
    { name: "apples", qty: 5, rating: 3 },
    { name: "bananas", qty: 7, rating: 1 },
    { name: "oranges", qty: 6, rating: 2 },
    { name: "avocados", qty: 3, rating: 5 }
];

for (const item of expected) {
    const actual = db.inventory.findOne({ name: item.name });

    if (!actual ||
        actual.qty !== item.qty ||
        actual.rating !== item.rating) {
        print("FAIL: Incorrect data for " + item.name);
        quit(1);
    }
}

const bananas = db.inventory.findOne({ name: "bananas" });

if (bananas.microsieverts !== 0.1) {
    print("FAIL: Incorrect bananas microsieverts value");
    quit(1);
}

print("PASS: All 4 inventory items are correct");
'
