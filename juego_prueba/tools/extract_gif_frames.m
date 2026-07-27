#import <Foundation/Foundation.h>
#import <ImageIO/ImageIO.h>

int main(int argc, const char *argv[]) {
	@autoreleasepool {
		NSFileManager *files = NSFileManager.defaultManager;
		for (int argument = 1; argument < argc; argument++) {
			NSURL *input = [NSURL fileURLWithPath:@(argv[argument])];
			CGImageSourceRef source = CGImageSourceCreateWithURL((__bridge CFURLRef)input, NULL);
			if (!source) return 1;
			NSString *direction = [input.URLByDeletingPathExtension.lastPathComponent componentsSeparatedByString:@"_"].lastObject;
			NSURL *outputDirectory = [input.URLByDeletingLastPathComponent URLByAppendingPathComponent:[@"walk_" stringByAppendingString:direction]];
			[files createDirectoryAtURL:outputDirectory withIntermediateDirectories:YES attributes:nil error:nil];
			for (size_t index = 0; index < CGImageSourceGetCount(source); index++) {
				CGImageRef image = CGImageSourceCreateImageAtIndex(source, index, NULL);
				NSURL *output = [outputDirectory URLByAppendingPathComponent:[NSString stringWithFormat:@"frame_%zu.png", index]];
				CGImageDestinationRef destination = CGImageDestinationCreateWithURL((__bridge CFURLRef)output, CFSTR("public.png"), 1, NULL);
				CGImageDestinationAddImage(destination, image, NULL);
				if (!CGImageDestinationFinalize(destination)) return 1;
				CFRelease(destination);
				CGImageRelease(image);
			}
			CFRelease(source);
		}
	}
	return 0;
}
