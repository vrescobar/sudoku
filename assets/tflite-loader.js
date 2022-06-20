var model = null;
if (typeof (Print) == "undefined") {
    Print = { postMessage: console.log }
} else {
    // we operate at android's webview
    // fetch = function (url) {
    //     return new Promise(function (resolve, reject) {
    //         var xhr = new XMLHttpRequest
    //         xhr.onload = function () {
    //             resolve(new Response(xhr.response, { status: xhr.status }))
    //         }
    //         xhr.onerror = function () {
    //             reject(new TypeError('Local request failed'))
    //         }
    //         xhr.open('GET', url)
    //         xhr.responseType = "arraybuffer";
    //         xhr.send(null)
    //     })
    // };
}

async function getModel() {
    if (model === null) {
        return await tf.loadLayersModel("./model.json");
    }
    else {
        return model;
    }
}

getModel().then((m) => {
    Print.postMessage("Model initialized");
    model = m;
});


function predict(input) {
    Print.postMessage("predict input: " + input);
    var tensor = tf.tensor4d(JSON.parse(input), [4, 28, 28, 1]);
    var p = model.predict(tensor);
    var r = JSON.stringify(Array.from(p.argMax(1).dataSync())[0]);
    Print.postMessage("predict response: " + r);
    return r;
}

window.predict = predict;