import tensorflow as tf
import os

# Original trained model
MODEL_PATH = "face_emotion_model.keras"

# Converted Flutter model
TFLITE_PATH = "face_emotion_model.tflite"

print("Loading facial emotion model...")

model = tf.keras.models.load_model(
    MODEL_PATH,
    compile=False
)

print("Model loaded successfully!")

print("Original input shape:", model.input_shape)
print("Original output shape:", model.output_shape)

# Convert Keras model to TensorFlow Lite
print("Converting model...")

converter = tf.lite.TFLiteConverter.from_keras_model(model)

tflite_model = converter.convert()

# Save converted model
with open(TFLITE_PATH, "wb") as file:
    file.write(tflite_model)

print("\nConversion successful!")

print("Saved model:", os.path.abspath(TFLITE_PATH))

print("File size:", round(len(tflite_model) / (1024 * 1024), 2), "MB")