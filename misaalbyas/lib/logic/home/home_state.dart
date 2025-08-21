import 'package:flutter/material.dart';
import 'package:misaalbyas/data/model/product_model.dart';

@immutable
abstract class ProductState {}

class ProductInitial extends ProductState {}
class ProductLoading extends ProductState {}
class ProductLoaded extends ProductState {
  final List<Product> products;
  ProductLoaded(this.products);
}

class HomeError extends ProductState {
  final String message;
  HomeError(this.message);
}