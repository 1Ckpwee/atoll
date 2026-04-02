import AppKit

enum iTerm2Bridge {

    static func jumpToSession(itermSessionId: String) {
        let safeId = itermSessionId.replacingOccurrences(of: "\"", with: "")
        let script = """
        tell application "iTerm2"
            activate
            repeat with w in windows
                repeat with t in tabs of w
                    repeat with s in sessions of t
                        if unique ID of s contains "\(safeId)" then
                            select t
                            tell w to select t
                            return
                        end if
                    end repeat
                end repeat
            end repeat
        end tell
        """
        runAppleScript(script)
    }

    static func jumpToProject(path: String) {
        let safePath = path.replacingOccurrences(of: "\"", with: "\\\"")

        let ttyScript = """
        tell application "iTerm2"
            activate
            repeat with w in windows
                repeat with t in tabs of w
                    repeat with s in sessions of t
                        try
                            set ttyPath to tty of s
                            if ttyPath is not "" then
                                set shellPid to (do shell script "lsof -t " & ttyPath & " 2>/dev/null | head -1")
                                if shellPid is not "" then
                                    set cwd to (do shell script "lsof -p " & shellPid & " -Fn 2>/dev/null | grep '^ncwd' | sed 's/^n//' || true")
                                    if cwd is "" then
                                        set cwd to (do shell script "lsof -p " & shellPid & " -Fn 2>/dev/null | grep '^n/' | head -1 | sed 's/^n//' || true")
                                    end if
                                    if cwd contains "\(safePath)" then
                                        tell w to select t
                                        return
                                    end if
                                end if
                            end if
                        end try
                    end repeat
                end repeat
            end repeat
        end tell
        """

        runAppleScript(ttyScript) { success in
            if !success {
                let nameScript = """
                tell application "iTerm2"
                    activate
                    repeat with w in windows
                        repeat with t in tabs of w
                            repeat with s in sessions of t
                                try
                                    set sName to name of s
                                    if sName contains "\(safePath)" then
                                        tell w to select t
                                        return
                                    end if
                                end try
                            end repeat
                        end repeat
                    end repeat
                end tell
                """
                runAppleScript(nameScript)
            }
        }
    }

    private static func runAppleScript(_ source: String, completion: ((Bool) -> Void)? = nil) {
        DispatchQueue.global(qos: .userInitiated).async {
            guard let script = NSAppleScript(source: source) else {
                DispatchQueue.main.async { completion?(false) }
                return
            }
            var error: NSDictionary?
            script.executeAndReturnError(&error)
            let ok = error == nil
            if let error = error {
                print("[iTerm2Bridge] AppleScript error: \(error[NSAppleScript.errorBriefMessage] ?? error)")
            }
            DispatchQueue.main.async { completion?(ok) }
        }
    }
}
