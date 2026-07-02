package main

import (
    "fmt"
    "net/http"
)

func sayHello(w http.ResponseWriter, r *http.Request) {
    fmt.Fprintln(w, "Hello, World!")
}

func main() {
    // Print a message to the console
    fmt.Println("Server is starting on http://localhost:8080")


	    http.HandleFunc("/", sayHello)
		   err := http.ListenAndServe(":8080", nil)
    if err != nil {
		    fmt.Println("Error starting server:", err)
    }
}

