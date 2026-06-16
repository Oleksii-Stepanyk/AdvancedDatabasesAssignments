// Setup
use bookstore

// Data Generation
db.books.insertMany([
    {
        "_id": ObjectId(),
        "title": "Clean Code",
        "author": "Robert C. Martin",
        "category": "Programming",
        "price": 35,
        "in_stock": true,
        "published_year": 2008,
        "rating": 4.8
    },
    {
        "_id": ObjectId(),
        "title": "Clean Architecture",
        "author": "Robert C. Martin",
        "category": "Programming",
        "price": 32,
        "in_stock": true,
        "published_year": 2017,
        "rating": 4.7
    },
    {
        "_id": ObjectId(),
        "title": "Refactoring",
        "author": "Martin Fowler",
        "category": "Programming",
        "price": 45,
        "in_stock": true,
        "published_year": 2018,
        "rating": 4.9
    },
    {
        "_id": ObjectId(),
        "title": "Patterns of Enterprise Application Architecture",
        "author": "Martin Fowler",
        "category": "Programming",
        "price": 42,
        "in_stock": false,
        "published_year": 2002,
        "rating": 4.6
    },
    {
        "_id": ObjectId(),
        "title": "The Pragmatic Programmer",
        "author": "Andrew Hunt",
        "category": "Programming",
        "price": 40,
        "in_stock": true,
        "published_year": 1999,
        "rating": 4.8
    },
    {
        "_id": ObjectId(),
        "title": "Introduction to Algorithms",
        "author": "Thomas H. Cormen",
        "category": "Programming",
        "price": 85,
        "in_stock": true,
        "published_year": 2009,
        "rating": 4.5
    },
    {
        "_id": ObjectId(),
        "title": "Design Patterns",
        "author": "Erich Gamma",
        "category": "Programming",
        "price": 50,
        "in_stock": true,
        "published_year": 1994,
        "rating": 4.6
    },
    {
        "_id": ObjectId(),
        "title": "Eloquent JavaScript",
        "author": "Marijn Haverbeke",
        "category": "Programming",
        "price": 30,
        "in_stock": true,
        "published_year": 2018,
        "rating": 4.7
    },
    {
        "_id": ObjectId(),
        "title": "Foundation",
        "author": "Isaac Asimov",
        "category": "Science Fiction",
        "price": 15,
        "in_stock": true,
        "published_year": 1951,
        "rating": 4.8
    },
    {
        "_id": ObjectId(),
        "title": "I, Robot",
        "author": "Isaac Asimov",
        "category": "Science Fiction",
        "price": 14,
        "in_stock": true,
        "published_year": 1950,
        "rating": 4.7
    },
    {
        "_id": ObjectId(),
        "title": "Dune",
        "author": "Frank Herbert",
        "category": "Science Fiction",
        "price": 20,
        "in_stock": false,
        "published_year": 1965,
        "rating": 4.9
    },
    {
        "_id": ObjectId(),
        "title": "Dune Messiah",
        "author": "Frank Herbert",
        "category": "Science Fiction",
        "price": 18,
        "in_stock": true,
        "published_year": 1969,
        "rating": 4.5
    },
    {
        "_id": ObjectId(),
        "title": "Children of Dune",
        "author": "Frank Herbert",
        "category": "Science Fiction",
        "price": 18,
        "in_stock": true,
        "published_year": 1976,
        "rating": 4.6
    },
    {
        "_id": ObjectId(),
        "title": "The Martian",
        "author": "Andy Weir",
        "category": "Science Fiction",
        "price": 15,
        "in_stock": true,
        "published_year": 2011,
        "rating": 4.8
    },
    {
        "_id": ObjectId(),
        "title": "Project Hail Mary",
        "author": "Andy Weir",
        "category": "Science Fiction",
        "price": 25,
        "in_stock": true,
        "published_year": 2021,
        "rating": 4.9
    },
    {
        "_id": ObjectId(),
        "title": "Neuromancer",
        "author": "William Gibson",
        "category": "Science Fiction",
        "price": 16,
        "in_stock": false,
        "published_year": 1984,
        "rating": 4.5
    },
    {
        "_id": ObjectId(),
        "title": "The Hobbit",
        "author": "J.R.R. Tolkien",
        "category": "Fantasy",
        "price": 15,
        "in_stock": true,
        "published_year": 1937,
        "rating": 4.9
    },
    {
        "_id": ObjectId(),
        "title": "The Fellowship of the Ring",
        "author": "J.R.R. Tolkien",
        "category": "Fantasy",
        "price": 20,
        "in_stock": true,
        "published_year": 1954,
        "rating": 4.9
    },
    {
        "_id": ObjectId(),
        "title": "The Two Towers",
        "author": "J.R.R. Tolkien",
        "category": "Fantasy",
        "price": 20,
        "in_stock": true,
        "published_year": 1954,
        "rating": 4.8
    },
    {
        "_id": ObjectId(),
        "title": "The Return of the King",
        "author": "J.R.R. Tolkien",
        "category": "Fantasy",
        "price": 20,
        "in_stock": false,
        "published_year": 1955,
        "rating": 4.9
    },
    {
        "_id": ObjectId(),
        "title": "The Name of the Wind",
        "author": "Patrick Rothfuss",
        "category": "Fantasy",
        "price": 25,
        "in_stock": true,
        "published_year": 2007,
        "rating": 4.8
    },
    {
        "_id": ObjectId(),
        "title": "The Wise Man's Fear",
        "author": "Patrick Rothfuss",
        "category": "Fantasy",
        "price": 28,
        "in_stock": true,
        "published_year": 2011,
        "rating": 4.7
    },
    {
        "_id": ObjectId(),
        "title": "The Way of Kings",
        "author": "Brandon Sanderson",
        "category": "Fantasy",
        "price": 30,
        "in_stock": true,
        "published_year": 2010,
        "rating": 4.9
    },
    {
        "_id": ObjectId(),
        "title": "Sapiens",
        "author": "Yuval Noah Harari",
        "category": "Non-Fiction",
        "price": 22,
        "in_stock": true,
        "published_year": 2011,
        "rating": 4.6
    },
    {
        "_id": ObjectId(),
        "title": "Homo Deus",
        "author": "Yuval Noah Harari",
        "category": "Non-Fiction",
        "price": 24,
        "in_stock": true,
        "published_year": 2015,
        "rating": 4.5
    },
    {
        "_id": ObjectId(),
        "title": "21 Lessons for the 21st Century",
        "author": "Yuval Noah Harari",
        "category": "Non-Fiction",
        "price": 20,
        "in_stock": false,
        "published_year": 2018,
        "rating": 4.4
    },
    {
        "_id": ObjectId(),
        "title": "Steve Jobs",
        "author": "Walter Isaacson",
        "category": "Non-Fiction",
        "price": 25,
        "in_stock": true,
        "published_year": 2011,
        "rating": 4.7
    },
    {
        "_id": ObjectId(),
        "title": "Leonardo da Vinci",
        "author": "Walter Isaacson",
        "category": "Non-Fiction",
        "price": 30,
        "in_stock": true,
        "published_year": 2017,
        "rating": 4.6
    },
    {
        "_id": ObjectId(),
        "title": "Benjamin Franklin",
        "author": "Walter Isaacson",
        "category": "Non-Fiction",
        "price": 22,
        "in_stock": true,
        "published_year": 2003,
        "rating": 4.5
    },
    {
        "_id": ObjectId(),
        "title": "The Code Breaker",
        "author": "Walter Isaacson",
        "category": "Non-Fiction",
        "price": 28,
        "in_stock": true,
        "published_year": 2021,
        "rating": 4.7
    }
])

// CRUD

// Create
db.books.insertMany([
    {
        "_id": ObjectId(),
        "title": "Clean Code 2",
        "author": "Robert C. Martin",
        "category": "Programming",
        "price": 50,
        "in_stock": true,
        "published_year": 2008,
        "rating": 3.5
    },
    {
        "_id": ObjectId(),
        "title": "Clean Architecture 2",
        "author": "Robert C. Martin",
        "category": "Programming",
        "price": 40,
        "in_stock": false,
        "published_year": 2017,
        "rating": 3.7
    },
    {
        "_id": ObjectId(),
        "title": "Refactoring 2",
        "author": "Martin Fowler",
        "category": "Programming",
        "price": 10,
        "in_stock": false,
        "published_year": 1999,
        "rating": 2.9
    },
    {
        "_id": ObjectId(),
        "title": "Patterns of Enterprise Application Architecture 2",
        "author": "Martin Fowler",
        "category": "Programming",
        "price": 42,
        "in_stock": false,
        "published_year": 2002,
        "rating": 4.6
    },
    {
        "_id": ObjectId(),
        "title": "The Pragmatic Programmer 2",
        "author": "Andrew Hunt",
        "category": "Programming",
        "price": 60,
        "in_stock": true,
        "published_year": 1999,
        "rating": 2.8
    }
])

// Read
db.books.find({ category: "Programming" })
db.books.find({ published_year: { $gt: 2015 } })
db.books.find({ price: { $gt: 40 } })
db.books.find({ in_stock: true })
db.books.find({ author: "George R.R. Martin" })
db.books.find({ rating: { $gt: 4.5 } })

// Update
db.books.updateOne({ _id: ObjectId('6a314fa289bb0b4e392a86de') }, { $set: { price: 40 } })
db.books.updateOne({ _id: ObjectId('6a314fa289bb0b4e392a86de') }, { $set: { in_stock: false } })
db.books.updateOne({ _id: ObjectId('6a314fa289bb0b4e392a86de') }, { $inc: { rating: 0.1 } })

// Delete
db.books.deleteOne({ _id: '6a314fa289bb0b4e392a86c9' })
db.books.deleteOne({ _id: '6a314fa289bb0b4e392a86ca' })

// Aggregation
db.books.aggregate([
    {
        $group: {
            _id: "$category",
            averagePrice: { $avg: "$price" }
        }
    }
])

db.books.aggregate([
    {
        $group: {
            _id: "$category",
            bookCount: { $sum: 1 }
        }
    }
])

db.books.aggregate([
    {
        $group: {
            _id: "$category",
            averageRating: { $avg: "$rating" }
        }
    }
])

db.books.aggregate([
    {
        $sort: {
            price: -1
        }
    },
    {
        $limit: 5
    }
])

// Optimization
db.books.find({
    category: "Programming",
    published_year: { $gte: 2015 }
}).explain("executionStats")

db.books.createIndex({
    category: 1,
    published_year: 1
})

db.books.find({
    category: "Programming",
    published_year: { $gte: 2015 }
}).explain("executionStats")