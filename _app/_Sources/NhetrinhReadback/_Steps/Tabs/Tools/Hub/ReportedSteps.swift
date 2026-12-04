import AppKit
import NhetrinhCore
import UniformTypeIdentifiers

/// NT-READBACK-1 (2026-12-01): what the headmate reported, checked in the installed app as a user meets it.
/// R56 NT-BUG-033, R57 NT-FEAT-064, R58 NT-BUG-030, R59 NT-BUG-031, R60-R62 NT-BUG-035.
enum ReportedSteps {
    static let all: [Step] = [
        Step(id: "R56", name: "a local address typed without a scheme opens over http", run: localWithoutScheme),
        Step(id: "R57", name: "a tab's row shows its title and full address as its tooltip", run: rowTooltip),
        Step(id: "R58", name: "a 500-character address stays on one line in the address bar", run: longAddress),
        Step(id: "R59", name: "Open With on a .pdf lists nhetrinh", run: pdfOpenWith),
        Step(id: "R60", name: "a link from another app brings the minimized window back", run: linkRestores),
        Step(id: "R61", name: "a link from another app shows the hidden app (⌘H)", run: linkUnhides),
        Step(id: "R62", name: "a link from another app starts nhetrinh and shows the link", run: linkStarts),
    ]

    /// R61 (NT-BUG-035 family): the app hidden as ⌘H hides it, then a link handed over: the window shows again.
    static func linkUnhides(_ app: AppSession) throws -> String {
        try ToolSteps.fresh(app)
        try IncomingStep.onlyOurs(app)
        try app.act(.window("Hide"), "nhetrinh > Hide (⌘H)")
        _ = try ToolSteps.until(app, within: 5, { !$0.windowShown }, else: { _ in "⌘H: the window is still shown" })
        let url = try LifecycleSteps.pages().url("/page/5")
        guard try IncomingStep.open(url) == 0 else { throw StepError.cannotDrive("open -g -b failed") }
        _ = try ToolSteps.until(app, within: 10, { $0.windowShown && $0.address == url }, else: {
            "a link to the hidden app: the window shown \($0.windowShown), the address \"\($0.address)\""
        })
        return "hidden (⌘H), then \(url) handed over: the window shows again, its tab shows the link"
    }

    /// R62 (NT-BUG-035 family): nhetrinh not running; a link starts it: the window shows with the link's tab.
    static func linkStarts(_ app: AppSession) throws -> String {
        app.quit()
        try IncomingStep.onlyOurs(app)
        guard LifecycleSteps.forgetSession() else { throw StepError.cannotDrive("the session could not be reset") }
        let url = try LifecycleSteps.pages().url("/page/5")
        try app.launch(probe: true, links: [URL(string: url)].compactMap { $0 })
        let state = try ToolSteps.until(app, within: 15, { $0.windowShown && $0.address == url }, else: {
            "started by a link: the window shown \($0.windowShown), the address \"\($0.address)\""
        })
        return "started by \(url): \(state.rows.count) tabs, the window shown, the link's tab selected"
    }

    /// R60 (NT-BUG-035): Window > Minimize, then a link handed over as another app does: the window comes back
    /// from the Dock and the link is its new tab.
    static func linkRestores(_ app: AppSession) throws -> String {
        try ToolSteps.fresh(app)
        try IncomingStep.onlyOurs(app)
        try app.act(.window("Minimize"), "Window > Minimize")
        _ = try ToolSteps.until(app, within: 5, { $0.minimized }, else: { _ in "Window > Minimize: not minimized" })
        let url = try LifecycleSteps.pages().url("/page/5")
        let status = try IncomingStep.open(url)
        guard status == 0 else { throw StepError.cannotDrive("open -g -b exited \(status)") }
        let state = try ToolSteps.until(app, within: 10, { !$0.minimized && $0.address == url }, else: {
            "a link from another app: minimized \($0.minimized), the address \"\($0.address)\""
        })
        return "minimized, then \(url) handed over: the window is back (minimized \(state.minimized)), "
            + "shown \(state.windowShown), the tab shows the link"
    }

    /// R56: `127.0.0.1:<port>/page/5` typed, Return: the page loads and the address reads `http://`.
    static func localWithoutScheme(_ app: AppSession) throws -> String {
        let pages = try LifecycleSteps.pages()
        let typed = "127.0.0.1:\(pages.port)/page/5"
        try ToolSteps.fresh(app)
        try app.act(.navigate(typed), "address bar: \(typed), Return")
        let state = try SheetDriving.title(app, TestPageContent.title(page: 5), after: "typed \(typed)", timeout: 15)
        try expect(state.address == "http://" + typed,
                   "the address bar shows \"\(state.address)\", not http://\(typed)")
        return "typed \(typed): \"\(state.title)\" loaded at \(state.address)"
    }

    /// R57: after a page loads, the selected tab's row tooltip is "title\naddress".
    static func rowTooltip(_ app: AppSession) throws -> String {
        try ToolSteps.fresh(app)
        let url = try ToolSteps.open(app, "/page/5", title: TestPageContent.title(page: 5))
        let wanted = "\(TestPageContent.title(page: 5))\n\(url)"
        let state = try ToolSteps.until(app, { $0.rowTips.contains(wanted) }, else: {
            "the rows' tooltips are \($0.rowTips.map { $0.replacingOccurrences(of: "\n", with: " | ") })"
        })
        let shown = wanted.replacingOccurrences(of: "\n", with: " | ")
        return "\(state.rowTips.count) row(s); one tooltip reads \"\(shown)\""
    }

    /// R58: a 500-character address in the field needs one line at the field's width (NT-BUG-030 needed two).
    static func longAddress(_ app: AppSession) throws -> String {
        try ToolSteps.fresh(app)
        let base = try LifecycleSteps.pages().url("/page/5?q=")
        let url = base + String(repeating: "a", count: 500 - base.count)
        try app.act(.navigate(url), "address bar: a 500-character address, Return")
        let state = try ToolSteps.until(app, within: 15, { $0.address == url }, else: {
            "the address bar shows \($0.address.count) characters, not the 500 typed"
        })
        try expect(state.addressLines == 1, "the 500-character address needs \(state.addressLines) lines, not 1")
        return "a \(url.count)-character address: \(state.addressLines) line at the field's width"
    }

    /// R59: Launch Services lists the installed app among the apps that open a PDF (the Finder's Open With).
    static func pdfOpenWith(_ app: AppSession) throws -> String {
        let apps = NSWorkspace.shared.urlsForApplications(toOpen: .pdf).map { $0.resolvingSymlinksInPath().path }
        let installed = AppSession.installed.resolvingSymlinksInPath().path
        try expect(apps.contains(installed), "Open With for a .pdf lists \(apps.count) app(s), not \(installed)")
        return "Open With for a .pdf lists \(apps.count) app(s), nhetrinh among them"
    }
}
