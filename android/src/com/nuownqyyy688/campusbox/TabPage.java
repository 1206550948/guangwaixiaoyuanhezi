package com.nuownqyyy688.campusbox;

import android.view.View;

/** 五个主页面共用的接口。 */
public interface TabPage {
    View getView();

    /** 状态变化时重建界面。 */
    void refresh();

    /** 每秒回调一次（只更新时间敏感的文本，开销很小）。 */
    void tick();
}
