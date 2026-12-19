

(function (module) {
	module.controller('PlayerImageUploadCtrl', ['$scope', 'API', '$upload', 'FileReaderJS', 'blockUI', 'inform', '$timeout', '$window', '$compile', '$rootScope', 'localStorageService',
		function ($scope, API, $upload, FileReaderJS, blockUI, inform, $timeout, $window, $compile, $rootScope, localStorageService) {

			var _sportsID = 0;
			$scope._sportsName = '';
			if (localStorage['_SelectedSportsId'] && localStorage['_SelectedSportsId'] !== '0') {
				_sportsID = localStorage['_SelectedSportsId'];
				$scope._sportsName = localStorage['_SelectedSportsName'];
			}
			var callBackFunction = null;
			$scope.isCoach = false;
			if (localStorage._UserType == 'Coach') {
				$scope.isCoach = true;
				if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
					_sportsID = parseInt(localStorage._OrgSportsId);
					$scope._sportsName = localStorage._OrgSportsName;
				}
			}
			else if (localStorage._UserType == 'Player') {
				if (localStorage._SelectedSportsId && localStorage._SelectedSportsId !== '0') {
					_sportsID = localStorage._SelectedSportsId;
					$scope._sportsName = localStorage._SelectedSportsName.toLowerCase();
				}
			}

			var _orgId = 0;
			if (localStorage._OrgId && localStorage._OrgId != '0') {
				_orgId = localStorage._OrgId;
			}

			var _userId = 0;

			// if parent 
			if (localStorage._UserType) {
				$scope._userType = localStorage._UserType;
			}
			var _selectedChildUserId = 0;
			var _selectdSportsId = 0;
			var _isParent = false;
			if ($scope._userType === "Parent") {
				_isParent = true;
				_selectedChildUserId = localStorageService.getSelectdChildUserId();
				_selectdSportsId = localStorage._SelectedSportsId;
			}

			$scope.imageTitle = '';
			$scope.imageDescription = '';
			$scope.listOfImages = [];

			$scope.imgPath = '';
			var onImageUploadSuccess = function (res) {
				$scope.imageTitle = '';
				$scope.imageDescription = '';
				inform.add("Request successful!!", { "type": "success", "ttl": 3000 });
				//Reset all the upload files.
				$(".k-upload-files").remove();
				$(".k-upload-status").remove();
				$(".k-upload.k-header").addClass("k-upload-empty");
				$(".k-upload-button").removeClass("k-state-focused");

				if (!res.response.IsError) {

					$scope.getProfileImagesList();

					if ($scope.$parent.isPlayerPerformanceCenter) {
						$scope.$parent.getProfileImagesList();
					}

					if ($scope.isCoach) {
						if (callBackFunction) {
							callBackFunction(_userId);
						}
					}
					if (!$scope.isCoach) {
						callBackFunction();
					}
				}

				$scope.$apply();
			};

			var _media = {
				images: []
			};

			$scope.saveEditedImage = function () {
				var model = {
					UserLibraryId: $scope.UserLibraryId,
					FileTitle: $scope.imageEditTitle,
					Description: $scope.imageEditDescription,
					UserId: _userId,
					OrgId: _orgId
				};

				API.post("/Library/RenameProfileImage", model).then(function (data) {
					global.slideModalShow('#imagePreviewEdit', '.page-header', 'M');
					$scope.$emit('eventEmitedNameImageEdit', _userId);
				});

				};


				$scope._imagesConfig = {
					async: {
						saveUrl: apiURL + "/Library/SaveProfileImage",
						autoUpload: false
					},
					error: function (e) {
						try {

							if (e.XMLHttpRequest.status === 400) {

								var err = JSON.parse(e.XMLHttpRequest.response);

								if (err['IsError'] === true) {
									var html = '';
									for (var i = 0; i < err['Message'].length; i++) {
										html += err['Message'][i].Value + '<br/>';
									}
									inform.add(html, { "type": "danger", "ttl": 3000, "html": true });
									$scope.$apply();
								}
							}
							$scope.uploadVideoTitle = "";
							$scope.uploadVideoDescription = "";
						} catch (e) {
							console.log('error on video upload');
						}
					},
					select: function (e) {
						if ((e.files.length + _media.images.length) > 5) {
							e.preventDefault();
							alert("Maximum only 5 image files are allowed to upload.");
						}
						else {
							for (var i = 0; i < e.files.length; i++) {
								if (e.files[i].rawFile.type !== "image/jpeg" && e.files[i].rawFile.type != "image/png") {
									e.preventDefault();
									alert("Only .jpg & .png image formats are allowed.");
									break;
								}
								else if (e.files[i].size > 5242880) {
									e.preventDefault();
									alert('File upload size limit is 5MB each');
									break;
								}
							}
						}
					},
					success: onImageUploadSuccess,
					upload: function (e) {

						if ($scope.isCoach) {
							e.data = {
								FileTitle: $scope.imageTitle,
								Description: $scope.imageDescription,
								SportsId: _sportsID,
								UserId: _userId,
								OrgId: _orgId
							};
						} else {
							e.data = {
								FileTitle: $scope.imageTitle,
								Description: $scope.imageDescription,
								SportsId: _sportsID
							};
						}

						if (_isParent) {
							e.data = {
								FileTitle: $scope.imageTitle,
								Description: $scope.imageDescription,
								SportsId: _selectdSportsId,
								UserId: _selectedChildUserId
							};
						}
						var xhr = e.XMLHttpRequest;
						xhr.addEventListener("readystatechange", function (e) {
							if (xhr.readyState === 1 /* OPENED */) {
								xhr.setRequestHeader('Authorization', "bearer " + localStorage._Token);
							}
						});
					},
					multiple: true,
					showFileList: true,
					files: []
				};

				var resetCurrentModel = function () {
					$scope.imgPath = "";
					$scope.currentImageTitle = "";
					$scope.currentImageDescription = "";
				};

				$scope.getProfileImagesList = function () {

					$('.new-playlist').removeClass('active-list');
					$('.new-playlist:first-child').addClass('active-list');

					var apiUrl = '';

					if ($scope.isCoach) {
						apiUrl = '/Library/GetUserProfileImagesByUserId/' + _userId + '/' + _sportsID;
					} else {
						apiUrl = '/Library/GetUserProfileImages/' + _sportsID;
					}

					if (_isParent) {
						apiUrl = '/Library/GetUserProfileImagesByUserId/' + _selectedChildUserId + '/' + _selectdSportsId;
					}

					API.get(apiUrl).then(function (data) {
						$scope.listOfImages = data.Data;
						if ($scope.listOfImages && $scope.listOfImages.length > 0) {
							$scope.imgPath = $scope.listOfImages[0].FilePath;
							$scope.currentImageTitle = $scope.listOfImages[0].FileTitle;
							$scope.currentImageDescription = $scope.listOfImages[0].Description;
						} else {
							resetCurrentModel();
						}
					});
				};

				$scope.imagePreview = function (item, evt) {
					evt.stopPropagation();
					$scope.imgPath = item.FilePath;
					$scope.currentImageTitle = item.FileTitle;
					$scope.currentImageDescription = item.Description;
					$('.new-playlist').removeClass('active-list');
					$(evt.currentTarget).parents('.new-playlist').addClass('active-list');
					//console.log($(evt.currentTarget).parents('.new-playlist'));
				};

				$scope.deleteImage = function (item) {
					if (confirm('Are you sure want to delete?')) {

						var apiUrl = '';
						if ($scope.isCoach) {
							apiUrl = '/Library/DeleteLibraryFiles?id=' + item.UserLibraryId + '&orgId=' + _orgId;
						} else {
							apiUrl = '/Library/DeleteLibraryFiles?id=' + item.UserLibraryId;
						}

						if (_isParent) {
							apiUrl = '/Library/DeleteLibraryFiles?id=' + item.UserLibraryId + '&userId=' + _selectedChildUserId;
						}

						API.delete(apiUrl).then(function () {
							$scope.getProfileImagesList();

							if ($scope.isCoach) {
								if (callBackFunction) {
									callBackFunction(_userId);
								}
							} else {
								callBackFunction();
							}

						});
					}
				};

				$scope.makePrimaryImage = function (item) {

					var apiUrl = '';
					if ($scope.isCoach) {
						apiUrl = '/Library/SetAsProfileVideoImage?id=' + item.UserLibraryId + '&orgId=' + _orgId;
					} else {
						apiUrl = '/Library/SetAsProfileVideoImage?id=' + item.UserLibraryId;
					}
					if (_isParent) {
						apiUrl = '/Library/SetAsProfileVideoImage?id=' + item.UserLibraryId + '&userId=' + _selectedChildUserId;
					}
					API.get(apiUrl).then(function (data) {
						$scope.getProfileImagesList();
						//if ($scope.isCoach) {
						//    if(callBackFunction)
						//    {
						//        callBackFunction(_userId);
						//    }
						//}
					});
				};

				$scope.$on('uploadImageSlider', function (evt, args, callBack) {
					callBackFunction = callBack;
					$scope.getProfileImagesList();
					global.slideModalShow('#PlayerImageUploadSlider', '.page-header', 'M');
				});

				$scope.PlayerImageUploadSliderCloseBtn = function () {
					global.slideModalShow('#PlayerImageUploadSlider', '.page-header', 'M');
					$('#PlayerImageUploadSlider.popupSlide').removeAttr('size');
				};

				$('#PlayerImageUploadSliderCompExp').click(function () {
					global.slideModalMinMax('#PlayerImageUploadSlider', '.page-header', 'M');
				});

				$scope.imagePreviewEditCloseBtn = function () {
					global.slideModalShow('#imagePreviewEdit', '.page-header', 'M');
					$('#imagePreviewEdit.popupSlide').removeAttr('size');
				};

				$('#imagePreviewEditCompExp').click(function () {
					global.slideModalMinMax('#imagePreviewEdit', '.page-header', 'M');
				});

				$scope.$on('uploadImageSliderFromCoach', function (evt, args, callBack) {
					callBackFunction = callBack;
					_userId = args.UserId;
					$scope.getProfileImagesList();
					global.slideModalShow('#PlayerImageUploadSlider', '.page-header', 'M');
				});

				$scope.$on('EditImageSliderFromCoach', function (evt, args, callBack) {
					callBackFunction = callBack;
					_userId = args.UserId;
					$scope.imgEditPath = args.FilePath;
					$scope.imageEditTitle = args.FileTitle;
					$scope.imageEditDescription = args.Description;
					$scope.currentImageEditTitle = args.FileTitle;
					$scope.currentImageEditDescription = args.Description;
					$scope.UserLibraryId = args.UserLibraryId;
					global.slideModalShow('#imagePreviewEdit', '.page-header', 'M');
				});


				var expandState = false;
				global.sliderResize();

			}]);

})(angular.module('PlayerImageUpload', []));