package com.nuownqyyy688.campusbox;

import android.content.Context;
import android.graphics.Canvas;
import android.graphics.LinearGradient;
import android.graphics.Paint;
import android.graphics.Path;
import android.graphics.RadialGradient;
import android.graphics.Shader;
import android.view.View;

/** 静态极光背景：线性渐变底 + 三团柔光；主题配色（蝴蝶结 / 小狗 / 蜜桃 / 星夜）再叠一层静态小图案。开销很低，老机型也不掉帧。 */
public final class BackdropView extends View {
    private final Paint paint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint blobPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Paint motifPaint = new Paint(Paint.ANTI_ALIAS_FLAG);
    private final Path motifPath = new Path();
    private boolean built = false;

    /** 图案分布（归一化 x、y、尺寸、旋转角度），与 iOS 的 BackdropMotifLayer 保持一致。 */
    private static final float[][] SPOTS = {
            {0.08f, 0.10f, 20f, -14f},
            {0.86f, 0.06f, 15f, 12f},
            {0.93f, 0.27f, 18f, -8f},
            {0.70f, 0.19f, 11f, 20f},
            {0.10f, 0.34f, 13f, 16f},
            {0.24f, 0.55f, 17f, -18f},
            {0.80f, 0.50f, 21f, 10f},
            {0.90f, 0.70f, 13f, -12f},
            {0.62f, 0.78f, 14f, 22f},
            {0.14f, 0.83f, 19f, 8f},
            {0.40f, 0.92f, 12f, -20f},
            {0.55f, 0.64f, 10f, 14f},
    };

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
        float factor = Theme.backdropFactor();
        blob(canvas, w * 0.92f, h * 0.08f, w * 0.85f, palette.primary, 0.16f * factor);
        blob(canvas, w * 0.05f, h * 0.42f, w * 0.75f, palette.secondary, 0.12f * factor);
        blob(canvas, w * 0.8f, h * 0.95f, w * 0.8f, palette.tertiary, 0.13f * factor);
        drawMotif(canvas, w, h, palette);
    }

    // MARK: - 主题点缀图案（蝴蝶结 / 爪印 / 爱心 / 星星）

    private void drawMotif(Canvas canvas, int w, int h, Theme.Palette palette) {
        if (palette.motif == null || "plain".equals(palette.motif)) return;
        float unit = w / 390f;
        float factor = Theme.backdropFactor();
        for (int i = 0; i < SPOTS.length; i++) {
            float[] spot = SPOTS[i];
            int color = (i % 3 == 1) ? palette.tertiary : palette.primary;
            motifPaint.setColor(Theme.withAlpha(color, 0.20f * factor));
            canvas.save();
            canvas.translate(spot[0] * w, spot[1] * h);
            canvas.rotate(spot[3]);
            drawShape(canvas, palette.motif, spot[2] * unit / 2f);
            canvas.restore();
        }
    }

    private void drawShape(Canvas canvas, String motif, float r) {
        if ("bow".equals(motif)) {
            motifPath.reset();
            motifPath.moveTo(0, 0);
            motifPath.lineTo(-1.15f * r, -0.62f * r);
            motifPath.lineTo(-1.15f * r, 0.62f * r);
            motifPath.close();
            motifPath.moveTo(0, 0);
            motifPath.lineTo(1.15f * r, -0.62f * r);
            motifPath.lineTo(1.15f * r, 0.62f * r);
            motifPath.close();
            canvas.drawPath(motifPath, motifPaint);
            canvas.drawOval(-0.26f * r, -0.34f * r, 0.26f * r, 0.34f * r, motifPaint);
        } else if ("paw".equals(motif)) {
            canvas.drawOval(-0.78f * r, -0.05f * r, 0.78f * r, 1.25f * r, motifPaint);
            float toe = 0.36f * r;
            canvas.drawCircle(-1.02f * r, -0.42f * r, toe, motifPaint);
            canvas.drawCircle(-0.38f * r, -0.92f * r, toe, motifPaint);
            canvas.drawCircle(0.38f * r, -0.92f * r, toe, motifPaint);
            canvas.drawCircle(1.02f * r, -0.42f * r, toe, motifPaint);
        } else if ("hearts".equals(motif)) {
            canvas.drawOval(-1.08f * r, -0.92f * r, 0.04f * r, 0.20f * r, motifPaint);
            canvas.drawOval(-0.04f * r, -0.92f * r, 1.08f * r, 0.20f * r, motifPaint);
            motifPath.reset();
            motifPath.moveTo(-1.0f * r, -0.12f * r);
            motifPath.lineTo(1.0f * r, -0.12f * r);
            motifPath.lineTo(0, 1.18f * r);
            motifPath.close();
            canvas.drawPath(motifPath, motifPaint);
        } else if ("stars".equals(motif)) {
            motifPath.reset();
            for (int i = 0; i < 10; i++) {
                double angle = i * Math.PI / 5 - Math.PI / 2;
                float length = (i % 2 == 0) ? r : r * 0.44f;
                float x = (float) (Math.cos(angle) * length);
                float y = (float) (Math.sin(angle) * length);
                if (i == 0) motifPath.moveTo(x, y);
                else motifPath.lineTo(x, y);
            }
            motifPath.close();
            canvas.drawPath(motifPath, motifPaint);
        }
    }
}
