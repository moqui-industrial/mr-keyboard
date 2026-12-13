spec({
    setup() { ec.artifactExecution.disableAuthz() },
    cleanup() { ec.artifactExecution.enableAuthz() },
})

feature("only the pinned English model matches the packaging profile", {
    when() {
        const verify = sha256 => call("keyboard.InputServices.check#VoiceModel", { sha256 }).matches
        return { good: verify("58fbe949992dafed917590d58bc12ca577b08b9957f0b3e0d7ee71b64bed3aa8"), bad: verify("wrong") }
    },
    then({ good, bad }) {
        good == true
        bad == false
    },
})
