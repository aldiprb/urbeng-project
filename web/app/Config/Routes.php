<?php

use CodeIgniter\Router\RouteCollection;

/**
 * @var RouteCollection $routes
 */

$routes->options('api/(:any)', static function () {
    return service('response')
        ->setStatusCode(200)
        ->setHeader('Access-Control-Allow-Origin', '*')
        ->setHeader('Access-Control-Allow-Headers', 'Origin, X-Requested-With, Content-Type, Accept, Authorization')
        ->setHeader('Access-Control-Allow-Methods', 'GET, POST, PUT, PATCH, DELETE, OPTIONS');
});

$routes->group('api', static function ($routes) {
    $routes->post('auth/register', 'AuthController::apiRegister');
    $routes->post('auth/login', 'AuthController::apiLogin');

    $routes->get('bengkel', 'WorkshopController::apiIndex');
    $routes->get('workshops', 'WorkshopController::apiIndex');
});

$routes->get('/', 'Home::index');
$routes->get('about', 'Home::about');

$routes->get('login', 'AuthController::login');
$routes->post('login', 'AuthController::authenticate');
$routes->get('register', 'AuthController::register');
$routes->post('register', 'AuthController::store');
$routes->get('logout', 'AuthController::logout', ['filter' => 'auth']);

$routes->get('find-workshop', 'WorkshopController::find');
$routes->get('recommendation', 'WorkshopController::recommendation');

$routes->get('workshop/(:num)', 'WorkshopController::detail/$1');
$routes->post('workshop/(:num)/review', 'WorkshopController::submitReview/$1');

$routes->group('', ['filter' => 'auth'], static function ($routes) {
    $routes->get('your-workshop', 'WorkshopController::yourWorkshop');
    $routes->post('your-workshop', 'WorkshopController::store');

    $routes->get('profile', 'ProfileController::index');
    $routes->post('profile/update', 'ProfileController::updateProfile');
});

$routes->group('admin', ['filter' => 'admin'], static function ($routes) {
    $routes->get('/', 'AdminController::index');
    $routes->get('bengkel', 'AdminController::workshops');
    $routes->get('bengkel/(:num)/edit', 'AdminController::editWorkshop/$1');
    $routes->post('bengkel/(:num)', 'AdminController::updateWorkshop/$1');
    $routes->post('bengkel/(:num)/status', 'AdminController::updateWorkshopStatus/$1');

    $routes->get('workshops', 'AdminController::workshops');
    $routes->get('workshops/(:num)/edit', 'AdminController::editWorkshop/$1');
    $routes->post('workshops/(:num)', 'AdminController::updateWorkshop/$1');
    $routes->post('workshops/(:num)/status', 'AdminController::updateWorkshopStatus/$1');
});