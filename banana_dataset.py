import numpy as np
import json
import skimage.io
import os
from mrcnn import utils

class BananaDataset(utils.Dataset):
    def load_banana(self, annotations_path, images_dir):
        """Load banana dataset using direct paths."""
        # Add classes
        self.add_class("banana", 1, "Leaf")
        self.add_class("banana", 2, "Cordana")
        self.add_class("banana", 3, "Healty")
        self.add_class("banana", 4, "Pestalotiopsis")
        self.add_class("banana", 5, "Sigatoka")

        # Verify paths exist
        if not os.path.exists(annotations_path):
            print(f"ERROR: Annotations file not found: {annotations_path}")
            return
            
        if not os.path.exists(images_dir):
            print(f"ERROR: Images directory not found: {images_dir}")
            return
            
        print(f"Loading annotations from: {annotations_path}")
        print(f"Images directory: {images_dir}")
            
        # Load annotations directly from the specified path
        with open(annotations_path) as f:
            coco_json = json.load(f)

        annotations = coco_json['annotations']
        images_info = {image['id']: image for image in coco_json['images']}
        
        # Group annotations by image_id for efficient mask creation
        image_annotations = {}
        for ann in annotations:
            image_id = ann['image_id']
            if image_id not in image_annotations:
                image_annotations[image_id] = []
            image_annotations[image_id].append(ann)
        
        # Add images with their annotations
        count = 0
        for img_id, img_info in images_info.items():
            image_path = os.path.join(images_dir, img_info['file_name'])
            
            # Skip if image file doesn't exist
            if not os.path.exists(image_path):
                continue
                
            # Get annotations for this image
            anns = image_annotations.get(img_id, [])
            
            # Store all masks and class_ids for this image
            masks = []
            class_ids = []
            
            for ann in anns:
                if 'segmentation' in ann and ann['segmentation']:
                    masks.append(ann['segmentation'])
                    class_ids.append(ann['category_id'])
            
            # Only add image if it has valid annotations
            if masks:
                self.add_image(
                    "banana",
                    image_id=img_id,
                    path=image_path,
                    width=img_info['width'],
                    height=img_info['height'],
                    masks=masks,
                    class_ids=class_ids
                )
                count += 1
            
        print(f"Added {count} images to dataset")

    def load_image(self, image_id):
        """Load the specified image."""
        try:
            image_path = self.image_info[image_id]['path']
            image = skimage.io.imread(image_path)
            # Convert grayscale to RGB if needed
            if image.ndim != 3:
                image = np.stack((image,)*3, axis=-1)
            return image
        except Exception as e:
            print(f"Error loading image {image_id}: {e}")
            # Return a small blank image as fallback
            return np.zeros((224, 224, 3), dtype=np.uint8)

    def image_reference(self, image_id):
        """Return the path of the image."""
        return self.image_info[image_id]['path']
        
    def load_mask(self, image_id):
        """Generate instance masks for an image.
        Returns:
        masks: A bool array of shape [height, width, instance count] with
            one mask per instance.
        class_ids: a 1D array of class IDs of the instance masks.
        """
        # If not a banana dataset image, delegate to parent class.
        image_info = self.image_info[image_id]
        if image_info["source"] != "banana":
            return super(self.__class__, self).load_mask(image_id)
            
        # Get mask information
        masks_data = image_info["masks"]
        class_ids = image_info["class_ids"]
        
        # Convert segmentation data to binary masks
        height = image_info["height"]
        width = image_info["width"]
        
        # Create empty mask array
        count = len(masks_data)
        mask = np.zeros([height, width, count], dtype=np.bool_)
        
        # Fill masks using COCO polygon format
        for i, segmentation in enumerate(masks_data):
            # Handle different segmentation formats
            if isinstance(segmentation, list):
                # Debug information
                print(f"Processing mask {i} for image {image_id}")
                print(f"Segmentation type: {type(segmentation)}, length: {len(segmentation)}")
                
                # Check if it's a list of polygons or a single polygon
                if len(segmentation) == 0:
                    continue
                    
                # COCO format can have multiple polygons per instance
                for polygon in segmentation:
                    if isinstance(polygon, list):
                        # It's a polygon list of coordinates
                        if len(polygon) >= 6:  # Need at least 3 points (x,y)
                            try:
                                # Convert to binary mask
                                polygon_mask = self.polygon_to_mask(polygon, height, width)
                                mask[:, :, i] = np.logical_or(mask[:, :, i], polygon_mask)
                            except Exception as e:
                                print(f"Error processing polygon: {e}")
                    else:
                        print(f"Unexpected polygon format: {type(polygon)}")
                        
            elif isinstance(segmentation, dict):
                # RLE format (Run Length Encoding)
                try:
                    import pycocotools.mask as mask_util
                    binary_mask = mask_util.decode(segmentation)
                    mask[:, :, i] = binary_mask
                except Exception as e:
                    print(f"Error decoding RLE mask: {e}")
            else:
                print(f"Unrecognized segmentation format: {type(segmentation)}")
        
        # Return mask and class IDs
        return mask.astype(np.bool_), np.array(class_ids, dtype=np.int32)
        
    def polygon_to_mask(self, polygon, height, width):
        """Convert polygon coordinates to binary mask."""
        # Create empty mask
        mask = np.zeros((height, width), dtype=np.bool_)
        
        # Convert polygon to pairs of x,y coordinates
        if len(polygon) < 6:
            return mask  # Not enough points
            
        # For COCO format, coordinates are [x1,y1,x2,y2,...] 
        # We need to convert to [[x1,y1], [x2,y2], ...]
        x_coords = polygon[0::2]  # Take every other starting from 0
        y_coords = polygon[1::2]  # Take every other starting from 1
        
        # Convert to integers
        x_coords = np.array(x_coords, dtype=np.int32)
        y_coords = np.array(y_coords, dtype=np.int32)
        
        # Clip coordinates to image boundaries
        x_coords = np.clip(x_coords, 0, width-1)
        y_coords = np.clip(y_coords, 0, height-1)
        
        # Create polygon mask
        from skimage.draw import polygon
        rr, cc = polygon(y_coords, x_coords)
        mask[rr, cc] = True
        
        return mask