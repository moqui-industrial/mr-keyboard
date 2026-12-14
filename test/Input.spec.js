spec({
    setup() { ec.artifactExecution.disableAuthz() },
    cleanup() { ec.artifactExecution.enableAuthz() },
})

feature("only the pinned English model matches the packaging profile", {
    when() {
        const verify = sha256 => call("keyboard.InputServices.check#VoiceModel", { sha256 }).matches
        return { good: verify("78e2b79fcf7271553a74402a76b771b09ea40117a39566a79f52235b23db6358"), bad: verify("wrong") }
    },
    then({ good, bad }) {
        good == true
        bad == false
    },
})
