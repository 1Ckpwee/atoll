import AppKit

enum iTerm2Bridge {
    /// Activate iTerm2 and switch to the tab containing the given session ID
    static func jumpToSession(itermSessionId: String) {
        let script = """
        tell application "iTerm2"
            activate
            repeat with w in windows
                repeat with t in tabs of w
                    repeat with s in sessions of t
                        if unique ID of s contains "\(itermSessionId)" then
                            select t
                            return
                        end if
                    end repeat
                end repeat
            end repeat
        end tell
        """
        runAppleScript(script)
    }

    /// Activate iTerm2 and switch to a tab whose session has the given working directory
    static func jumpToProject(path: String) {
        let script = """
        tell application "iTerm2"
            activate
            repeat with w in windows
                repeat with t in tabs of w
                    repeat with s in sessions of t
                        set p to variable named "path" of s
                        if p contains "\(path)" then
                            select t
                            return
                        end if
                    end repeat
                end repeat
            end repeat
        end tell
        """
        runAppleScript(script)
    }

    private static func runAppleScript(_ source: String) {
        DispatchQueue.global(qos: .userInitiated).async {
            if let script = NSAppleScript(source: source) {
                var error: NSDictionary?
                script.executeAndReturnError(&error)
                if let error = error {
                    print("[iTerm2Bridge] AppleScript error: \(error)")
                }
            }
        }
    }
}
