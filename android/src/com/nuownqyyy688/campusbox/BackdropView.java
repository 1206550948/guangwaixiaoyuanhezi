package com.nuownqyyy688.campusbox;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.LinearGradient;
import android.graphics.Paint;
import android.graphics.RadialGradient;
import android.graphics.Shader;
import android.view.View;

/** 静态极光背景：线性渐变底 + 三团柔光，一次性绘制，开销很低，老机型也不掉帧。 */
public final class BackdropView extends View {
    private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint blobPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private boolean built = false;

    public BackdropView(Context context) {
        super(context);
        setLayerType(LAYER_TYPE_SOFTWARE, null);
    }

    @Override
    protected void onSizeChanged(int w, int h, int oldw, int oldh) {
        super.onSizeChanged(w, h, oldw, oldh);
        built = false;
        if (w > 0 && h > 0) build(w, h);
    }

    private void build(int w, int h) {
        Theme.Palette palette = Theme.current;
        paint.setShader(new LinearGradient(0, 0, w * 0.35f, h, palette.bgTop, palette.bgBottom, Shader.TileMode.CLAMP));
        built = true;
    }

    private void blob(Canvas canvas, float cx, float cy, float radius, int color, float alpha) {
        blobPaint.setShader(new RadialGradient(cx, cy, radius,
                Theme.withAlpha(color, alpha), Theme.withAlpha(color, 0f), Shader.TileMode.CLAMP));
        canvas.drawCircle(cx, cy, radius, blobPaint);
    }

    @Override
    protected void onDraw(Canvas canvas) {
        super.onDraw(canvas);
        int w = getWidth();
        int h = getHeight();
        if (w == 0 || h == 0) return;
        if (!built) build(w, h);
        canvas.drawRect(0, 0, w, h, paint);
        Theme.Palette palette = Theme.current;
        blob(canvas, w * 0.92f, h * 0.08f, w * 0.85f, palette.primary, 0.16f);
        blob(canvas, w * 0.05f, h * 0.42f, w * 0.75f, palette.secondary, 0.12f);
        blob(canvas, w * 0.8f, h * 0.95f, w * 0.8f, palette.tertiary, 0.13f);
    }
}
