global GTTPBridge
try(destroyDialog GTTPBridge)catch()
rollout GTTPBridge "Codex | Max 2021" width:270
(
    local io = dotNetClass "System.IO.File"
    local rootDir = @"E:\GTTP\MaxAI"
    local cmdPath = rootDir + "\\command.ms"
    local answer = rootDir + "\\result.txt"
    label state "Connected - waiting"
    checkbutton enabledBtn "Listen" checked:true width:230
    timer poll interval:750 active:true
    on enabledBtn changed val do (
        poll.active = val
        state.text = if val then "Listening" else "Paused"
    )
    on poll tick do (
        if (io.Exists cmdPath) and not (io.Exists answer) do (
            poll.active = false
            try (
                local code = io.ReadAllText cmdPath
                io.Delete cmdPath
                local reply = "Cancelled"
                if code == "#status" then (
                    reply = "Max " + ((maxVersion())[1] as string) + " | objects " + (objects.count as string) + " | selected " + (selection.count as string)
                ) else (
                    if code.count > 1200 then reply = "ERROR: script too long"
                    else if queryBox code title:"Run this MAXScript? Only approve trusted code" default:false do (
                        try (undo "Codex" on (reply = (execute code) as string))
                        catch (reply = "ERROR: " + (getCurrentException()))
                    )
                )
                io.WriteAllText (answer + ".tmp") reply
                io.Move (answer + ".tmp") answer
                state.text = "Done - waiting"
                poll.active = true
            ) catch (
                state.text = "Paused - see Listener"
                enabledBtn.checked = false
                format "Bridge error: %\n" (getCurrentException())
            )
        )
    )
)
createDialog GTTPBridge
