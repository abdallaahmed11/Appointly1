import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:Appointly/viewmodels/update_profile_viewmodel.dart';
import 'package:Appointly/shared/app_colors.dart';

class UpdateProfileView extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final viewModel = context.watch<UpdateProfileViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text('Update Profile'),
        leading: IconButton(
          icon: Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      backgroundColor: kLightBackgroundColor,
      body: viewModel.isLoading
          ? Center(child: CircularProgressIndicator(color: kPrimaryColor))
          : SingleChildScrollView(
        padding: EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _buildTextField(
              controller: TextEditingController(text: viewModel.userEmail),
              label: 'Email Address',
              hint: '',
              icon: Icons.email_outlined,
              enabled: false,
            ),
            SizedBox(height: 20),

            _buildTextField(
              controller: viewModel.nameController,
              label: 'Full Name',
              hint: 'Enter your full name',
              icon: Icons.person_outline,
            ),
            SizedBox(height: 20),

            _buildTextField(
              controller: viewModel.phoneController,
              label: 'Phone Number',
              hint: 'Enter your phone number',
              icon: Icons.phone_outlined,
              keyboardType: TextInputType.phone,
            ),
            SizedBox(height: 20),

            _buildTextField(
              controller: viewModel.cityController,
              label: 'City',
              hint: 'Enter your city (e.g., Cairo)',
              icon: Icons.location_city_outlined,
            ),
            SizedBox(height: 20),

            _buildTextField(
              controller: viewModel.bioController,
              label: 'Bio / About Me',
              hint: 'Tell us something about yourself...',
              icon: Icons.edit_outlined,
              maxLines: 3,
            ),
            SizedBox(height: 30),

            if (viewModel.errorMessage != null)
              Padding(
                padding: const EdgeInsets.only(bottom: 12.0),
                child: Text(
                  viewModel.errorMessage!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.red, fontSize: 14),
                ),
              ),

            ElevatedButton(
              onPressed: viewModel.isSaving
                  ? null
                  : () async {
                bool success = await viewModel.saveChanges();
                if (success && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Profile updated successfully!')),
                  );
                  Navigator.of(context).pop(true);
                }
              },
              child: viewModel.isSaving
                  ? SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                  : Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
    bool enabled = true,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
        ),
        SizedBox(height: 8),
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          enabled: enabled,
          decoration: InputDecoration(
            hintText: hint,
            prefixIcon: Icon(icon, color: Colors.grey[600]),
            filled: true,
            fillColor: enabled ? Colors.white : Colors.grey[100],
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey[300]!),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: kPrimaryColor, width: 2),
            ),
            disabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey[200]!),
            ),
          ),
        ),
      ],
    );
  }
}