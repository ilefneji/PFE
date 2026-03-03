import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/config_controller.dart';

class ConfigPage extends StatelessWidget {
  const ConfigPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final ConfigController controller = Get.find<ConfigController>();
    final TextEditingController priceController = TextEditingController();

    return Scaffold(
      appBar: AppBar(
        title: Text('configuration'.tr),
        centerTitle: true,
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        if (controller.config.value != null) {
          // Set the initial value for the text field
          priceController.text = controller.config.value!.priceSubscription.toString();
        }

        return Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'configuration_settings'.tr,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 24),
              
              // Price Subscription Field
              Text(
                'price_subscription'.tr,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: priceController,
                decoration: InputDecoration(
                  border: const OutlineInputBorder(),
                  hintText: 'enter_subscription_price'.tr,
                  prefixIcon: const Icon(Icons.attach_money),
                ),
                keyboardType: TextInputType.number,
              ),
              
              const SizedBox(height: 24),
              
              // Error message display
              if (controller.errorMessage.value.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(8),
                  color: Colors.red.shade100,
                  child: Text(
                    controller.errorMessage.value,
                    style: TextStyle(color: Colors.red.shade900),
                  ),
                ),
              
              const SizedBox(height: 24),
              
              // Save Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: controller.isUpdating.value
                      ? null
                      : () async {
                          final double? price = double.tryParse(priceController.text);
                          if (price != null) {
                            final result = await controller.updateConfig(
                              priceSubscription: price,
                            );
                            if (result) {
                              Get.snackbar(
                                'success'.tr,
                                'configuration_updated'.tr,
                                backgroundColor: Colors.green.shade100,
                                colorText: Colors.green.shade900,
                              );
                            }
                          } else {
                            Get.snackbar(
                              'error'.tr,
                              'please_enter_valid_price'.tr,
                              backgroundColor: Colors.red.shade100,
                              colorText: Colors.red.shade900,
                            );
                          }
                        },
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: controller.isUpdating.value
                      ? const CircularProgressIndicator()
                      : Text(
                          'save_configuration'.tr,
                          style: const TextStyle(fontSize: 16),
                        ),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }
}
