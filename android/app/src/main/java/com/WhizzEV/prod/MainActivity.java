package com.WhizzEV.prod;

import android.content.Intent;
import android.os.Bundle;
import android.util.Log;
import androidx.annotation.Nullable;
import com.easebuzz.payment.kit.PWECouponsActivity;
import java.util.HashMap;
import java.util.Map;
import datamodels.PWEStaticDataModel;
import io.flutter.embedding.android.FlutterActivity;
import io.flutter.plugin.common.MethodCall;
import io.flutter.plugin.common.MethodChannel;

public class MainActivity extends FlutterActivity {
    private static final String CHANNEL = "easebuzz";
    MethodChannel.Result channel_result;
    private boolean start_payment = true;

    @Override
    protected void onCreate(@Nullable Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        start_payment = true;

        new MethodChannel(getFlutterEngine().getDartExecutor().getBinaryMessenger(), CHANNEL).setMethodCallHandler(
                new MethodChannel.MethodCallHandler() {
                    @Override
                    public void onMethodCall(MethodCall call, MethodChannel.Result result) {
                        channel_result = result;
                        if (call.method.equals("payWithEasebuzz")) {
                            if (start_payment) {
                                start_payment = false;
                                startPayment(call.arguments);
                            }
                        } else {
                            result.notImplemented();
                        }
                    }
                }
        );
    }

    private void startPayment(Object arguments) {
        try {
            // Use direct Map casting. This is safer than Gson for this specific bridge.
            Map<String, Object> map = (Map<String, Object>) arguments;

            Intent intentProceed = new Intent(getActivity(), PWECouponsActivity.class);
            intentProceed.setFlags(Intent.FLAG_ACTIVITY_REORDER_TO_FRONT);

            // Iterate and put extras as Strings
            for (Map.Entry<String, Object> entry : map.entrySet()) {
                String key = entry.getKey();
                Object value = entry.getValue();

                // Log for debugging (will show in logcat if connected)
                // Log.d("Easebuzz", "Key: " + key + " Value: " + String.valueOf(value));

                intentProceed.putExtra(key, String.valueOf(value));
            }

            startActivityForResult(intentProceed, PWEStaticDataModel.PWE_REQUEST_CODE);
        } catch (Exception e) {
            start_payment = true;
            Map<String, Object> error_map = new HashMap<>();
            Map<String, Object> error_desc_map = new HashMap<>();
            String error_desc = "exception occured:" + e.getMessage();
            error_desc_map.put("error", "Exception");
            error_desc_map.put("error_msg", error_desc);
            error_map.put("result", "payment_failed");
            error_map.put("payment_response", error_desc_map);

            if (channel_result != null) {
                channel_result.success(error_map);
            }
        }
    }

    @Override
    protected void onActivityResult(int requestCode, int resultCode, Intent data) {
        if (data != null) {
            if (requestCode == PWEStaticDataModel.PWE_REQUEST_CODE) {
                start_payment = true;
                Map<String, Object> error_map = new HashMap<>();
                String result = data.getStringExtra("result");
                String payment_response = data.getStringExtra("payment_response");

                // Basic validation
                if (result == null) result = "payment_failed";
                if (payment_response == null) payment_response = "{}";

                try {
                    // Return result as a Map
                    Map<String, Object> responseMap = new HashMap<>();
                    responseMap.put("result", result);
                    // Note: In a real app you might want to parse the JSON string 'payment_response'
                    // back into a Map here, but passing it as a string is safer to avoid crashes.
                    // The Flutter side can parse the JSON string.
                    responseMap.put("payment_response", JsonConverter.convertToMap(new org.json.JSONObject(payment_response)));

                    if (channel_result != null) {
                        channel_result.success(responseMap);
                    }
                } catch (Exception e) {
                    Map<String, Object> error_desc_map = new HashMap<>();
                    error_desc_map.put("error", result);
                    error_desc_map.put("error_msg", payment_response);
                    error_map.put("result", result);
                    error_map.put("payment_response", error_desc_map);

                    if (channel_result != null) {
                        channel_result.success(error_map);
                    }
                }
            } else {
                super.onActivityResult(requestCode, resultCode, data);
            }
        } else {
            super.onActivityResult(requestCode, resultCode, data);
        }
    }
}