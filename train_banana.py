import os
import sys
import json
import numpy as np
import tensorflow as tf
import imgaug
from keras.callbacks import ModelCheckpoint, ReduceLROnPlateau, EarlyStopping

# Very Important
tf.compat.v1.disable_eager_execution()

# Import Mask R-CNN
ROOT_DIR = os.path.abspath("./")
sys.path.append(ROOT_DIR)
from mrcnn.config import Config
from mrcnn import model as modellib
from banana_dataset import BananaDataset

# Configuration class for Banana detection
class BananaConfig(Config):
    NAME = "banana"
    NUM_CLASSES = 1 + 5  
    GPU_COUNT = 1
    IMAGES_PER_GPU = 2
    STEPS_PER_EPOCH = 100
    VALIDATION_STEPS = 10
    BACKBONE = "resnet50"
    DETECTION_MIN_CONFIDENCE = 0.7


TRAIN_IMAGES_DIR = "/Users/divyanshsingh/Desktop/maskrcnn/dataset/train"
TRAIN_ANNOTATIONS = "/Users/divyanshsingh/Desktop/maskrcnn/dataset/train/_annotations.coco.json"
VAL_IMAGES_DIR = "/Users/divyanshsingh/Desktop/maskrcnn/dataset/valid" 
VAL_ANNOTATIONS = "/Users/divyanshsingh/Desktop/maskrcnn/dataset/valid/_annotations.coco.json"
COCO_WEIGHTS_PATH = "/Users/divyanshsingh/Desktop/maskrcnn/mask_rcnn_coco.h5"
MODEL_DIR = "/Users/divyanshsingh/Desktop/maskrcnn/logs"

def main():
    # Initialize configuration
    config = BananaConfig()
    config.display()

    # Create train dataset
    print("Loading training dataset...")
    dataset_train = BananaDataset()
    dataset_train.load_banana(TRAIN_ANNOTATIONS, TRAIN_IMAGES_DIR)
    dataset_train.prepare()
    
    # Create validation dataset
    print("Loading validation dataset...")
    dataset_val = BananaDataset()
    dataset_val.load_banana(VAL_ANNOTATIONS, VAL_IMAGES_DIR)
    dataset_val.prepare()

    # Print dataset statistics
    print("Total images in train:", len(dataset_train.image_ids))
    print("Total images in valid:", len(dataset_val.image_ids))
    
    # Verify at least some images were loaded
    if len(dataset_train.image_ids) == 0:
        print("ERROR: No training images were loaded. Please check your paths and annotations.")
        return
        
    if len(dataset_val.image_ids) == 0:
        print("WARNING: No validation images were loaded. Using training data for validation.")
        dataset_val = dataset_train

    # Create model
    model = modellib.MaskRCNN(mode="training", config=config, model_dir=MODEL_DIR)

    # Load pre-trained weights (COCO)
    model.load_weights(COCO_WEIGHTS_PATH, by_name=True,
                    exclude=["mrcnn_class_logits", "mrcnn_bbox_fc", 
                              "mrcnn_bbox", "mrcnn_mask"])

    # Callbacks
    callbacks = [
        ModelCheckpoint('best_model.h5', monitor='val_loss', save_best_only=True, mode='min'),
        ReduceLROnPlateau(monitor='val_loss', factor=0.5, patience=5, min_lr=0.00001, verbose=1),
        EarlyStopping(monitor='val_loss', patience=10, verbose=1)
    ]

    # Augmentation
    augmentation = imgaug.augmenters.Fliplr(0.5) 

    # Phase 1: Train heads
    print("\nTraining network heads...\n")
    model.train(dataset_train, dataset_val,
                learning_rate=config.LEARNING_RATE,
                epochs=30,
                layers='heads',
                augmentation=augmentation,
                custom_callbacks=callbacks)

    # Phase 2: Fine tune all layers
    print("\nFine tuning all layers...\n")
    model.train(dataset_train, dataset_val,
                learning_rate=config.LEARNING_RATE / 10,
                epochs=100,
                layers='all',
                augmentation=augmentation,
                custom_callbacks=callbacks)



if __name__ == "__main__":
    try:
        # Print information about paths to help troubleshoot
        print(f"Working directory: {os.getcwd()}")
        print(f"Training data path: {TRAIN_IMAGES_DIR} - Exists: {os.path.exists(TRAIN_IMAGES_DIR)}")
        print(f"Training annotations: {TRAIN_ANNOTATIONS} - Exists: {os.path.exists(TRAIN_ANNOTATIONS)}")
        print(f"COCO weights: {COCO_WEIGHTS_PATH} - Exists: {os.path.exists(COCO_WEIGHTS_PATH)}")
        
        main()
    except Exception as e:
        import traceback
        print(f"ERROR: {e}")
        traceback.print_exc()