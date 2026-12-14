#import "YACapsuleBackdrop.h"
#import <math.h>

// Private Core Animation ABI. Keep the dynamic calls isolated from SwiftUI.
typedef struct { CGPoint source; CGFloat x, y, z; } YAVertex;
typedef struct { unsigned int indices[4]; float weights[4]; } YAFace;

@protocol YAMeshFactory
+ (id)meshTransformWithVertexCount:(NSUInteger)count vertices:(YAVertex *)vertices
                         faceCount:(NSUInteger)faces faces:(YAFace *)quads
                depthNormalization:(NSString *)normalization;
@end

@protocol YAFilterFactory
+ (id)filterWithType:(NSString *)type;
@end

static id YACapsuleMesh(CGSize size) {
    Class<YAMeshFactory> factory = NSClassFromString(@"CAMeshTransform");
    if (![(id)factory respondsToSelector:@selector(meshTransformWithVertexCount:vertices:faceCount:faces:depthNormalization:)]) return nil;

    CGFloat width = size.width, height = size.height;
    CGFloat radius = MIN(width, height) * 0.5;
    CGFloat band = MIN(12.0, radius * 0.65);
    NSUInteger cols = MIN(512, ceil(width / 3.0)), rows = MIN(96, ceil(height / 2.0));
    NSUInteger stride = cols + 1, count = stride * (rows + 1);
    NSMutableData *points = [NSMutableData dataWithLength:count * sizeof(YAVertex)];
    NSMutableData *faces = [NSMutableData dataWithLength:cols * rows * sizeof(YAFace)];
    YAVertex *vertices = points.mutableBytes;
    YAFace *quads = faces.mutableBytes;
    for (NSUInteger j = 0; j <= rows; ++j) {
        CGFloat y = height * j / rows;
        for (NSUInteger i = 0; i <= cols; ++i) {
            CGFloat x = width * i / cols;
            // Distance and normal from the nearest point on the capsule axis.
            CGFloat dx = x - MIN(width - radius, MAX(radius, x));
            CGFloat dy = y - height * 0.5;
            CGFloat distance = hypot(dx, dy);
            CGFloat t = MIN(1, MAX(0, (radius - distance) / band));
            // Bend only the rim. The central region samples the live background 1:1.
            CGFloat shift = MIN(20, radius * 0.72) * (1 - t) * (1 - t);
            CGFloat scale = distance > 0 ? 1 - shift / distance : 1;
            unsigned int k = (unsigned int)(j * stride + i);
            CGPoint source = CGPointMake((x - dx + dx * scale) / width,
                                         (y - dy + dy * scale) / height);
            vertices[k] = (YAVertex){source, x / width, y / height, 0};
            if (i < cols && j < rows) {
                unsigned int next = k + (unsigned int)stride;
                quads[j * cols + i] = (YAFace){{k, k + 1, next + 1, next}, {0}};
            }
        }
    }
    return [factory meshTransformWithVertexCount:count vertices:vertices
                                      faceCount:cols * rows faces:quads depthNormalization:@"none"];
}

@implementation YACapsuleBackdrop {
    CALayer *_backdrop;
    UIVisualEffectView *_fallback;
    CGSize _meshSize;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    CGSize size = self.bounds.size;
    if (CGRectIsEmpty(self.bounds) || CGSizeEqualToSize(_meshSize, size)) return;
    _meshSize = size;
    if (_fallback) {
        _fallback.frame = self.bounds;
        return;
    }
    [CATransaction begin];
    [CATransaction setDisableActions:YES];
    @try {
        id mesh = YACapsuleMesh(size);
        if (mesh && !_backdrop) {
            Class layerClass = NSClassFromString(@"CABackdropLayer");
            Class<YAFilterFactory> filters = NSClassFromString(@"CAFilter");
            if ([layerClass isSubclassOfClass:CALayer.class] &&
                [(id)filters respondsToSelector:@selector(filterWithType:)]) {
                id blur = [filters filterWithType:@"gaussianBlur"];
                if (blur) {
                    [blur setValue:@4.0 forKey:@"inputRadius"];
                    _backdrop = [layerClass layer];
                    _backdrop.filters = @[blur];
                    [self.layer addSublayer:_backdrop];
                }
            }
        }
        if (mesh && _backdrop) {
            _backdrop.frame = self.bounds;
            [_backdrop setValue:mesh forKey:@"meshTransform"];
        } else {
            [self useSystemBlur];
        }
    } @catch (NSException *exception) {
        [self useSystemBlur];
    } @finally {
        [CATransaction commit];
    }
}

- (void)useSystemBlur {
    [_backdrop removeFromSuperlayer];
    _backdrop = nil;
    _fallback = [[UIVisualEffectView alloc] initWithEffect:
        [UIBlurEffect effectWithStyle:UIBlurEffectStyleSystemUltraThinMaterialDark]];
    _fallback.frame = self.bounds;
    [self addSubview:_fallback];
}
@end
