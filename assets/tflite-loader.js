var model = null;
var assets_prefix = "./";

if (typeof (Print) == "undefined") {
    // we operate at a browser
    assets_prefix = "./assets/assets/";
    Print = { postMessage: console.log }
} else {
    // we operate at android's webview
}
// tf.enableDebugMode();

async function getModel() {
    if (model === null) {
        await tf.ready();
        return await tf.loadLayersModel(assets_prefix + "model.json");
    }
    else {
        return model;
    }
}

getModel().then((m) => {
    Print.postMessage("Model initialized");
    model = m;
});

Print.postMessage("it worked, I am in initialized!")

function predict(input) {
    Print.postMessage("predict input: " + input);
    var tensor = tf.tensor(JSON.parse(input), [1, 28, 28, 1]);
    var p = model.predict(tensor);
    var r = Array.from(p.argMax(1).dataSync());
    Print.postMessage("predict response: " + r);
    return r[0];
}

window.predict = predict;