import cv2
import numpy as np
import time
import json
import io
from opcua import Client, ua
from collections import deque
import tensorflow as tf
import threading

# Load architecture from config.json
with open(r"C:\Temp\MobileNetV3Large_Final2.keras\config.json", "r") as f:
    config = json.load(f)

model = tf.keras.models.model_from_json(json.dumps(config))
model.load_weights(r"C:\Temp\MobileNetV3Large_Final2.keras\model.weights.h5")

print("Model loaded successfully!")
class_names = ['Bottom', 'Cylinder', 'Top']

# Global variable to store latest prediction
latest_prediction = " "
latest_confidence = 0.0
latest_result = 0


CIRCLE_RADIUS = 40

LABEL_THICKNESS = 2
PREDICTION_THICKNESS = 3

LABEL_COLOR = (180, 180, 180)


def display_window():
    cv2.namedWindow("Vision System Monitor", cv2.WINDOW_NORMAL)
    while True:
        rect = cv2.getWindowImageRect("Vision System Monitor")
        w = rect[2] if rect[2] > 0 else 600
        h = rect[3] if rect[3] > 0 else 400

        display = np.zeros((h, w, 3), dtype=np.uint8)

        sx = w / 600
        sy = h / 400

        # Title
        cv2.putText(display, "Vision System",
                    (int(150 * sx), int(50 * sy)),
                    cv2.FONT_HERSHEY_SIMPLEX, 1.2 * min(sx, sy),
                    (255, 255, 255), 2)

        # Divider line
        cv2.line(display, (0, int(70 * sy)), (w, int(70 * sy)),
                 (100, 100, 100), 1)

        # Detected label
        cv2.putText(display, "Detected:",
                    (int(30 * sx), int(130 * sy)),
                    cv2.FONT_HERSHEY_SIMPLEX, 0.8 * min(sx, sy),
                    LABEL_COLOR, LABEL_THICKNESS)

        # Part name
        cv2.putText(display, latest_prediction,
                    (int(30 * sx), int(210 * sy)),
                    cv2.FONT_HERSHEY_SIMPLEX, 1.8 * min(sx, sy),
                    (255, 255, 255), PREDICTION_THICKNESS)

        # Confidence
        cv2.putText(display, f"Confidence: {latest_confidence:.1%}",
                    (int(30 * sx), int(290 * sy)),
                    cv2.FONT_HERSHEY_SIMPLEX, 0.8 * min(sx, sy),
                    LABEL_COLOR, LABEL_THICKNESS)

        # Status circle
        if latest_result == -1:
            circle_color = (0, 0, 255)
        elif latest_result == 0:
            circle_color = (100, 100, 100)
        else:
            circle_color = (0, 255, 0)

        circle_x = int(w - 80 * sx)
        circle_y = int(210 * sy)
        scaled_radius = int(CIRCLE_RADIUS * min(sx, sy))
        cv2.circle(display, (circle_x, circle_y), scaled_radius, circle_color, -1)

        cv2.imshow("Vision System Monitor", display)

        if cv2.waitKey(100) & 0xFF == ord('q'):
            break

    cv2.destroyAllWindows()


class VisionSystem():

    def __init__(self, opca_url:str="opc.tcp://localhost:4840"):
        self._opca_url = opca_url
        self._trigger_varname = "trigger_vision"
        self._result_varname = "vision_result"
        self._result_queue = deque()
        
    def run(self):
        self._connected = self.connect()
        display_thread = threading.Thread(target=display_window, daemon=True)
        display_thread.start()
        while self._connected:
            if self._result_queue:
                self._result_var.set_value(ua.Variant(self._result_queue.popleft(), ua.VariantType.Int16))
            time.sleep(0.1)  

    def connect(self)->bool:
        self._client = Client(self._opca_url)
        try:
            self._client.connect()
            print("OPCUA Client connected.")

            subscription = self._client.create_subscription(100, self)

            self._trigger_var = self._client.get_node("ns=4;s=|var|CODESYS Control Win V3 x64.Application.GVL.trigger_vision")
            subscription.subscribe_data_change(self._trigger_var)

            self._result_var = self._client.get_node("ns=4;s=|var|CODESYS Control Win V3 x64.Application.GVL.vision_result")
            self._result_var.set_value(ua.Variant(0, ua.VariantType.Int16))

            print("OPCUA Client ready.")
            return True

        except Exception as e:
            print(f"Exception setting up OPCUA communication: {e}")
            return False
    
    def datachange_notification(self, node, val, data):
        if self._trigger_varname == node.nodeid.Identifier.split('.')[-1]:
            if val is True:
                self.vision_program()

    def send_vision_result(self, result:int=0):
        self._result_queue.append(result)

    def vision_program(self):
        pass


class MyVisionProg(VisionSystem):
    
    def __init__(self, opca_url:str="opc.tcp://localhost:4840"):
        super().__init__(opca_url)
        self.previous_result = 0

    def vision_program(self):
        global latest_prediction, latest_confidence, latest_result

        img = cv2.imread(r"C:\Users\a25franu.HS\Simumatik\workspace\cameras\Saved_View_3.png")
        
        if img is None:
            print("Image not found")
            latest_prediction = "Image not found"
            latest_confidence = 0.0
            latest_result = -1
            self.send_vision_result(-1)
            return

        img_size = (224, 224)
        img_rgb = cv2.cvtColor(img, cv2.COLOR_BGR2RGB)
        img_tf = tf.image.resize(img_rgb, img_size)
        img_tf = tf.cast(img_tf, tf.float32)
        img_tf = tf.expand_dims(img_tf, axis=0)
        
        pred = model.predict(img_tf, verbose=0)
        pred_idx = np.argmax(pred[0])
        pred_class = class_names[pred_idx]
        confidence = float(pred[0][pred_idx])

        latest_prediction = pred_class
        latest_confidence = confidence
        
        print(f"[ Predicted: {pred_class} ({confidence:.3f})]")

        if confidence < 0.90:
            print("Low confidence - classified as defect")
            latest_prediction = "Defected Part"
            latest_result = -1
            self.send_vision_result(5)
            return

        if pred_class == "Bottom":
            latest_result = 1
            self.send_vision_result(1)
            self.previous_result = 0
            
        elif pred_class == "Cylinder" and self.previous_result == 0:
            latest_result = 2
            self.send_vision_result(2)
            self.previous_result = 2

        elif pred_class == "Cylinder" and self.previous_result == 2:
            latest_result = 3
            self.send_vision_result(3)       
            self.previous_result = 0

        elif pred_class == "Top":
            latest_result = 4
            self.send_vision_result(4)
            self.previous_result = 0
            
        else:
            print("Unknown product")
            latest_result = 5
            self.send_vision_result(-1)


if __name__ == "__main__":
    vision = MyVisionProg(opca_url="opc.tcp://localhost:4840")
    vision.run()