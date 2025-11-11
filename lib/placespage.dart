import 'dart:convert';
import 'dart:developer';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class PlacesPage extends StatefulWidget {
  const PlacesPage({super.key});

  @override
  State<PlacesPage> createState() => _PlacesPageState();
}

class _PlacesPageState extends State<PlacesPage> {
  bool vis = false;
  bool statusVis = false;
  String status = '';
  List<dynamic> placesData = [];
  List<String> locations = ['All locations','Johor', 'Kedah', 'Kelantan', 'Melaka', 'Negeri Sembilan', 'Pahang', 'Perak', 'Perlis', 'Penang', 'Sabah', 'Sarawak', 'Selangor', 'Terengganu', 'Kuala Lumpur', 'Labuan', 'Putrajaya'];
  String selectedLocation = 'All locations';
  late double screenWidth, screenHeight;

  @override
  Widget build(BuildContext context) {
    screenHeight = MediaQuery.of(context).size.height;
    screenWidth = MediaQuery.of(context).size.width;
    if (screenWidth > 600) {
      screenWidth = 600;
    }

    return Scaffold(
      appBar: AppBar(title: Text('MYplaces'), backgroundColor: Colors.amber),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: SizedBox(
            width: screenWidth,
            child: Column(
              children: [
                SizedBox(height: 20),
                Padding(
                  padding: const EdgeInsets.fromLTRB(10, 0, 10, 0),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 300,
                        child: DropdownButtonFormField<String>(
                          initialValue: selectedLocation,
                          decoration: InputDecoration(
                            labelText: 'Select Location',
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20))
                          ),
                          items: locations.map((String location) {
                            return DropdownMenuItem<String>(
                              value: location,
                              child: Text(location),
                            );
                          }).toList(), 
                          onChanged: (String? newValue) {
                            setState(() {
                              selectedLocation = newValue!;
                            });
                          }
                        )
                      ),
                      SizedBox(width: 25),
                      Visibility(visible: vis, child: CircularProgressIndicator()),
                    ],
                  ),
                ),
                SizedBox(height: 10),
          
                ElevatedButton(
                  onPressed: () {
                    statusVis = false;
                    status = '';
                    getDetails();
                  },
                  child: Text('Get Place Details'),
                ),
                
                SizedBox(height: 10),
          
                Visibility(
                  visible: statusVis,
                  child: Text(
                    status,
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                placesData.isEmpty 
                  ? Center() : 
                  Expanded(
                    child: ListView.builder(
                      itemCount: placesData.length,
                      itemBuilder: (context, index) {
                        String name = placesData[index]['name'];
                        String category = placesData[index]['category'];
                        String description = placesData[index]['description'];
                        var rating = placesData[index]['rating'];
                        String imageURL = placesData[index]['image_url'];
                        String contact = placesData[index]['contact'];
                        String state = placesData[index]['state'];
                        var longitude = placesData[index]['longitude'];
                        var latitude = placesData[index]['latitude'];
          
                        return Card(
                          child: InkWell(
                            onTap: () {
                              showDialog(context: context, builder: (context) {
                                return AlertDialog(
                                  title: Image.network(
                                    imageURL,
                                    errorBuilder: (context, exception, stackTrace) {
                                      return Icon(Icons.broken_image, size: 200);
                                    },
                                  ),
                                  content: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(category), 
                                      SizedBox(height: 10),
                                      Text(description),
                                      SizedBox(height: 10),
                                      Text('Contact: $contact'),
                                      SizedBox(height: 10),
                                      Text('$latitude, $longitude'),
                                    ],
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () {
                                        Navigator.of(context).pop();
                                      },
                                      child: Text('Close'),
                                    ),
                                  ],
                                );
                              });
                            },
                            child: ListTile(
                              title: Text(name),
                              subtitle: Text(state),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.star),
                                  SizedBox(width: 1),
                                  Text(rating.toString(), style: TextStyle(fontSize: 16),),
                                ],
                              ),
                              leading: Image.network(
                                imageURL, 
                                width: 50, 
                                height: 50, 
                                errorBuilder: (context, exception, stackTrace) {
                                  return Icon(Icons.broken_image, size: 50);
                                },
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void getDetails() async {
    var response;
    placesData = [];
    vis = true;
    final location = (selectedLocation == 'All locations')
        ? ''
        : selectedLocation;
    setState(() {});

    try {
      response = await http.get(
            Uri.parse(
              'https://slumberjer.com/teaching/a251/locations.php?state=$location&category=&name=',
            ),
          ).timeout(
            const Duration(seconds: 10),
            onTimeout: () {
              throw Exception('Request timed out');
            });
    } catch (e) {
      log('Error getting places: $e');
      status = 'Error getting places: $e';
      statusVis = true;
      vis = false;
      setState(() {});
      return;
    }

    if (response.statusCode != 200) {
      log('Error getting places: ${response.statusCode}');
      status = 'Error getting places: ${response.statusCode}';
      statusVis = true;
      vis = false;
      setState(() {});
      return;
    }
    if (response.body.isEmpty) {
      log('Error getting places: Empty response');
      status = 'Error getting places: Empty response';
      statusVis = true;
      setState(() {});
      return;
    }
    if (response.body.contains('error')) {
      log('Error getting places: ${response.body}');
      status = 'Error getting places: ${response.body}';
      statusVis = true;
      vis = false;
      setState(() {});
      return;
    }

    try {
      placesData = json.decode(response.body);
    } catch (e) {
      log('Error parsing places data: $e');
      status = 'Error parsing places data: $e';
      statusVis = true;
      vis = false;
      setState(() {});
      return;
    }

    if (placesData.isEmpty) {
      log('Error getting places: Location not found');
      status = 'Error getting places: Location not found';
      statusVis = true;
      vis = false;
      placesData = []; //reset data
      setState(() {});
      return;
    }

    vis = false;
    setState(() {});
  }
}