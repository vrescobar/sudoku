function hello(name) {
    var message = "I got :" + name + " bytes";
    Print.postMessage(message);
    return 4;
}
window.hello = hello;
console.log("hi from js");

/* 

*/