package com.nuownqyyy688.campusbox;

import android.content.Context;
import android.graphics.Matrix;
import android.graphics.PointF;
import android.view.MotionEvent;
import android.view.ScaleGestureDetector;
import android.widget.ImageView;

/** 支持双指缩放与单指拖动的图片视图，用于查看离线校区地图。 */
public final class ZoomImageView extends ImageView {
    private final Matrix matrix = new Matrix();
    private final float[] values = new float[9];
    private final ScaleGestureDetector scaleDetector;
    private float baseScale = 1f;
    private float scale = 1f;
    private float tx = 0f;
    private float ty = 0f;
    private float lastX;
    private float lastY;
    private boolean dragging = false;
    private boolean initialized = false;

    public ZoomImageView(Context context) {
        super(context);
        setScaleType(ScaleType.MATRIX);
        scaleDetector = new ScaleGestureDetector(context, new ScaleGestureDetector.SimpleOnScaleGestureListener() {
            @Override
            public boolean onScale(ScaleGestureDetector detector) {
                float factor = detector.getScaleFactor();
                float next = Math.max(1f, Math.min(5f, scale * factor));
                factor = next / scale;
                scale = next;
                float cx = detector.getFocusX();
                float cy = detector.getFocusY();
                tx = cx - (cx - tx) * factor;
                ty = cy - (cy - ty) * factor;
                applyMatrix();
                return true;
            }
        });
    }

    @Override
    protected void onSizeChanged(int w, int h, int oldw, int oldh) {
        super.onSizeChanged(w, h, oldw, oldh);
        initialized = false;
        post(new Runnable() {
            @Override
            public void run() {
                fitCenter();
            }
        });
    }

    private void fitCenter() {
        if (getDrawable() == null || getWidth() == 0 || getHeight() == 0) return;
        float dw = getDrawable().getIntrinsicWidth();
        float dh = getDrawable().getIntrinsicHeight();
        if (dw <= 0 || dh <= 0) return;
        baseScale = Math.min(getWidth() / dw, getHeight() / dh);
        scale = 1f;
        tx = (getWidth() - dw * baseScale) / 2f;
        ty = (getHeight() - dh * baseScale) / 2f;
        initialized = true;
        applyMatrix();
    }

    private void applyMatrix() {
        matrix.reset();
        matrix.postScale(baseScale * scale, baseScale * scale);
        // 约束平移范围，图片边缘不会拖出可视区域
        if (getDrawable() != null) {
            float dw = getDrawable().getIntrinsicWidth() * baseScale * scale;
            float dh = getDrawable().getIntrinsicHeight() * baseScale * scale;
            float minTx = Math.min(0, getWidth() - dw);
            float minTy = Math.min(0, getHeight() - dh);
            tx = Math.min(0, Math.max(minTx, tx));
            ty = Math.min(0, Math.max(minTy, ty));
        }
        matrix.postTranslate(tx, ty);
        setImageMatrix(matrix);
    }

    @Override
    public boolean onTouchEvent(MotionEvent event) {
        if (!initialized) fitCenter();
        scaleDetector.onTouchEvent(event);
        switch (event.getActionMasked()) {
            case MotionEvent.ACTION_DOWN:
                lastX = event.getX();
                lastY = event.getY();
                dragging = true;
                break;
            case MotionEvent.ACTION_MOVE:
                if (dragging && !scaleDetector.isInProgress() && event.getPointerCount() == 1) {
                    float x = event.getX();
                    float y = event.getY();
                    tx += x - lastX;
                    ty += y - lastY;
                    lastX = x;
                    lastY = y;
                    applyMatrix();
                }
                break;
            case MotionEvent.ACTION_POINTER_DOWN:
                dragging = false;
                break;
            case MotionEvent.ACTION_UP:
            case MotionEvent.ACTION_CANCEL:
                dragging = false;
                break;
            default:
                break;
        }
        return true;
    }
}
