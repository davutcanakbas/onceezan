import SwiftUI

/// What stands between the user and a working app: no place yet, a missing permission,
/// a sound output that cannot be faded.
struct NoticeStack: View {
    @Environment(AppModel.self) private var model
    var isCompact = false
    let choosePlace: () -> Void

    var body: some View {
        let texts = model.texts

        if !model.settings.located {
            NoticeRow(
                symbol: "mappin.and.ellipse", text: texts.noticeNoPlace,
                buttonTitle: texts.choosePlace, isCompact: isCompact, action: choosePlace
            )
        }
        if model.settings.pauseMedia && !model.canPressKeys {
            NoticeRow(
                symbol: "exclamationmark.triangle.fill", text: texts.noticePermission,
                detail: texts.noticePermissionDetail,
                buttonTitle: texts.allow, isCompact: isCompact, action: model.requestKeyPermission
            )
        }
        if let remark = model.output.remark(texts) {
            NoticeRow(symbol: "speaker.badge.exclamationmark", text: remark, isCompact: isCompact)
        }
    }
}
