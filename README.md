# DDA Raycast Visualization

[![MIT license](https://img.shields.io/badge/License-MIT-blue.svg)](https://lbesson.mit-license.org/)
![Maintainer](https://img.shields.io/badge/maintainer-caetanoag-blue)

Implementation of DDA Raycast algorithm based on [this article](https://lodev.org/cgtutor/raycasting.html). That project was just a learning project, but will serve as a base for future, more ambitious projects involving Robotics and Graphics Programming, such as 2.5D engines and LiDAR Simulations.

!["Image preview showing the map and some rays"](assets/preview.png)
## Pre-requisites

* **Runtime**: Install **Love2D** [here](https://www.love2d.org/)

## Running the program

### Clone the repository:

```
git clone https://github.com/caetanoag/raycasting-dda
cd raycasting-dda
```
### Run using `love`

From the root of the project

```bash
love .
```

A window should open and you will be able to interact with the demonstration.

## Controlling the Robot:


### Movementation

| Action     | Key |
|------------|-----|
| Move Up    | `w` |
| Move Down  | `s` |
| Move Left  | `a` |
| Move Right | `d` |

### FOV and Rays Count

| Action     | Key |
|------------|-----|
| FOV Up     | `e` |
| FOV Down   | `q` |
| Rays Up    | `f` |
| Rays Down  | `g` |


## License

This project is distributed based on the MIT License.
