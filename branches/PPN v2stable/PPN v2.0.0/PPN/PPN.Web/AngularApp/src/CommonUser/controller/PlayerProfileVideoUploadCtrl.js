

(function (module) {
	module.controller('PlayerProfileVideoUploadCtrl', ['$scope', 'API', '$upload', 'FileReaderJS', 'blockUI', 'inform', '$timeout', '$window', '$compile', '$rootScope', 'localStorageService',
		function ($scope, API, $upload, FileReaderJS, blockUI, inform, $timeout, $window, $compile, $rootScope, localStorageService) {

			var _sportsID = 0;
			$scope._sportsName = '';

			var callBackFunction = null;

			$scope.isCoach = false;
			if (localStorage._UserType === 'Coach') {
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
			var _editVideo = false;
			if (localStorage._OrgId && localStorage._OrgId != '0') {
				_orgId = localStorage._OrgId;
			}

			// if parent 
			if (localStorage._UserType) {
				$scope._userType = localStorage._UserType;
			}
			var _selectedChildUserId = 0;
			var _selectedSportsId = 0;
			var _isParent = false;
			if ($scope._userType === "Parent") {
				_isParent = true;
				_selectedChildUserId = localStorageService.getSelectdChildUserId();
				_selectedSportsId = localStorage._SelectedSportsId;
			}
			$scope.videoCategory = {
				CategoryId: 0,
				VideoCategoryList: []
			};

			var getVideoCategory = function () {
				var sendToObj = {};
				sendToObj.OrgId = _orgId;
				sendToObj.SportId = _sportsID;
				API.getWithParams('/Library/GetVideoCategory', sendToObj).then(function (data) {
					$scope.videoCategory.VideoCategoryList = (data && data.Data) ? data.Data : [];
					if (!_editVideo) {
						$scope.videoCategory.CategoryId = $scope.videoCategory.VideoCategoryList[1].FileCategoryId; //default select Skilled video.
					}
				}, function (err) {
				});
			};

			$scope.urlModel = {};
			_userId = 0;
			$scope.listOfURL = [];
			$scope.videoListWithThumb = [];
			$scope.isUploadVideoSection = false;
			$scope.isUrlVideosSection = false;
			$scope.isLoadListFirst = true;

			var getVideoUrlListAndPlay = function () {

				var apiUrl = '';
				if ($scope.isCoach) {
					apiUrl = "/Library/GetUserProfileVideos/" + _userId + '/' + _sportsID;
				} else {
					apiUrl = "/Library/GetMyProfileVideos/" + _sportsID;
				}
				if (_isParent) {
					apiUrl = "/Library/GetUserProfileVideos/" + _selectedChildUserId + '/' + _selectedSportsId;
				}
				API.get(apiUrl).then(function (data) {
					$scope.listOfURL = [];
					$scope.listOfURL = data['Data'];

					if ($scope.listOfURL && $scope.listOfURL.length > 0) {

						if ($scope.listOfURL[0].IsUrl) {
							if ($scope.listOfURL[0].FileUrl.indexOf("youtube.com") > -1) {

								$scope.isUrlPreviewSection = true;
								$scope.isUploadPreviewSection = false;
								$("#videoPreviewId").html("");
								playYouTubeVideo($scope.listOfURL[0].FileUrl);

							} else {
								$scope.isUrlPreviewSection = false;
								$scope.isUploadPreviewSection = false;
								$("#videoPreviewId").html("");
								$("#videoPreviewIdURL").html("");

							}

						} else {

							if ($scope.listOfURL[0].FileType && $scope.listOfURL[0].FileType == "V" && $scope.listOfURL[0].FileType != "") {
								$scope.isUrlPreviewSection = false;
								$scope.isUploadPreviewSection = true;

								$("#videoPreviewIdURL").html("");
								$("#videoPreviewId").html('');

								$timeout(function () {
									$scope.videoPreview($scope.listOfURL[0]);
								}, 500);
							}
						}
						$scope.currentPlayVideoTitle = $scope.listOfURL[0].FileTitle;
						$scope.description = $scope.listOfURL[0].Description;
					}

				});

			};

			$scope.makePrimaryVideo = function (item) {

				$('.new-playlist').removeClass('active-list');
				$('.new-playlist:first-child').addClass('active-list');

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
					$scope.isLoadListFirst = false;
					getVideoUrlListAndPlay();

				});
			};

			$scope.getVideoUrlList = function () {

				var apiUrl = '';
				if ($scope.isCoach) {
					apiUrl = "/Library/GetUserProfileVideos/" + _userId + '/' + _sportsID;
				} else {
					apiUrl = "/Library/GetMyProfileVideos/" + _sportsID;
				}
				if (_isParent) {
					apiUrl = "/Library/GetUserProfileVideos/" + _selectedChildUserId + '/' + _selectedSportsId;
				}

				API.get(apiUrl).then(function (data) {
					$scope.listOfURL = data['Data'];
					$scope.videoListWithThumb = data['Data'];
					function set2(yurl, index) {

						if (yurl && yurl.indexOf('youtube.com') > -1) {

							var name = '';
							var url = '';

							name = 'v';
							url = yurl;

							name = name.replace(/[\[]/, "\\[").replace(/[\]]/, "\\]");
							var regex = new RegExp("[\\?&]" + name + "=([^&#]*)");
							var results = regex.exec(url);
							var thumb = results === null ? "" : decodeURIComponent(results[1].replace(/\+/g, " "));

							url = 'http://img.youtube.com/vi/' + thumb + '/default.jpg';
							$scope.videoListWithThumb[index].ThumbImg = url;
							$scope.$apply();
							return url;
						}
					}
					function async(set2, fileUrl, index, callback) {
						setTimeout(function () {
							var timg = set2(fileUrl, index);
							callback(timg);
						}, 500);
					};

					if ($scope.videoListWithThumb && $scope.videoListWithThumb.length > 0) {
						for (var i = 0; i < $scope.videoListWithThumb.length; i++) {
							async(set2, $scope.videoListWithThumb[i].FileUrl, i, function (timg) {
								// console.log('call back');
								//if ($scope.videoListWithThumb[i].IsPrimary && $scope.videoListWithThumb[i].IsPrimary == true) {
								//    $scope.playIndex = i;
								//} else {
								//    $scope.playIndex = 0;
								//}
							});
						}
					}

					if ($scope.isLoadListFirst) {
						$scope.UploadProfileVideo();
						$scope.isUrlVideosSection = true;
					}

					if ($scope.listOfURL === null || $scope.listOfURL.length == 0) {
						$scope.currentPlayVideoTitle = "";
						$scope.description = "";
						$("#videoPreviewId").html("");
						$("#videoPreviewIdURL").html("");
					}

					if ($scope.listOfURL && $scope.listOfURL.length == 1) {
						if (!$scope.isLoadListFirst) {
							$scope.playAfterSaveVideo();
						}
					}

				});
			};
			$scope.saveEditedVideo = function () {
				var model = {
					UserLibraryId: $scope.UserLibraryId,
					FileTitle: $scope.uploadVideoTitle,
					Description: $scope.uploadVideoDescription,
					UserId: _userId,
					OrgId: _orgId,
					FileCategoryId: $scope.videoCategory.CategoryId
				};
				API.post("/Library/RenameProfileVideo", model).then(function (data) {
					global.slideModalShow('#EditProfileVideo', '.page-header', 'L');
					$scope.$emit('eventEmitedNameVideoEdit', _userId);
				});

			};


			$scope.deleteLibraryFiles = function (item) {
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
						$scope.isLoadListFirst = false;
						$scope.getVideoUrlList();
						if ($scope.isCoach) {
							if (callBackFunction) {
								callBackFunction(_userId);
							}
						}
						else {
							if (callBackFunction) {
								callBackFunction();
							}
						}
					});
				}
			};

			///file upload
			$scope._videoConfig = {
				async: {
					saveUrl: apiURL + "/Library/SaveProfileVideo",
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

					if (e.files[0].size > 26214400) {
						e.preventDefault();
						alert('Video size limit is 25MB only');
					}
				},
				success: function (res) {
					$scope.isLoadListFirst = false;
					$scope.getVideoUrlList();

					if ($scope.isCoach) {
						if (callBackFunction) {
							callBackFunction(_userId);
						}
					} else {
						if (callBackFunction) {
							callBackFunction();
						}
					}

					$scope.uploadVideoTitle = "";
					$scope.uploadVideoDescription = "";
					inform.add("Request successful!!", { "type": "success", "ttl": 3000 });

					//Reset all the upload files.
					$(".k-upload-files").remove();
					$(".k-upload-status").remove();
					$(".k-upload.k-header").addClass("k-upload-empty");
					$(".k-upload-button").removeClass("k-state-focused");
					$scope.$apply();
				},
				upload: function (e) {

					if ($scope.isCoach) {
						e.data = {
							FileTitle: $scope.uploadVideoTitle,
							Description: $scope.uploadVideoDescription,
							SportsId: _sportsID,
							UserId: _userId,
							OrgId: _orgId,
							CategoryId: $scope.videoCategory.CategoryId
						};

					} else {
						e.data = {
							FileTitle: $scope.uploadVideoTitle,
							Description: $scope.uploadVideoDescription,
							SportsId: _sportsID,
							CategoryId: $scope.videoCategory.CategoryId
						};
					}

					if (_isParent) {
						e.data = {
							FileTitle: $scope.uploadVideoTitle,
							Description: $scope.uploadVideoDescription,
							SportsId: _selectedSportsId,
							UserId: _selectedChildUserId,
							CategoryId: $scope.videoCategory.CategoryId
						};
					}

					var xhr = e.XMLHttpRequest;
					xhr.addEventListener("readystatechange", function (e) {
						if (xhr.readyState === 1 /* OPENED */) {
							xhr.setRequestHeader('Authorization', "bearer " + localStorage._Token);
						}
					});
				},
				multiple: false,
				files: []
			};

			$scope.playAfterSaveVideo = function () {
				if ($scope.listOfURL && $scope.listOfURL.length > 0) {
					if ($scope.listOfURL[0].IsUrl && $scope.listOfURL[0].FileUrl) {
						if ($scope.listOfURL[0].FileUrl.indexOf("youtube.com") > -1) {
							$("#videoPreviewId").html('');
							$scope.isUrlPreviewSection = true;
							$scope.isUploadPreviewSection = false;
							playYouTubeVideoInUpload($scope.listOfURL[0].FileUrl);
						} else {
							// window.open($scope.listOfURL[0].FileUrl, '_blank');
						}
					} else {
						if ($scope.listOfURL[0].FilePath && $scope.listOfURL[0].FilePath != "") {
							$scope.isUrlPreviewSection = false;
							$scope.isUploadPreviewSection = true;
							$("#videoPreviewId").html('');
							var videlem;
							var sourceMP4;
							var _tempVideoPath = "";
							_tempVideoPath = apiURL + "/Library/PlayVideo/" + $scope.listOfURL[0].FileGuid + "?access_token=" + localStorage._Token + "&t=" + (new Date()).getMilliseconds();
							videlem = document.createElement("video");
							videlem.controls = "true";
							//videlem.autoplay = "true";
							sourceMP4 = document.createElement("source");
							sourceMP4.type = "video/mp4";
							sourceMP4.src = _tempVideoPath;
							videlem.appendChild(sourceMP4);
							$("#videoPreviewId").append(videlem);
						}
					}
					$scope.currentPlayVideoTitle = $scope.listOfURL[0].FileTitle;
					$scope.description = $scope.listOfURL[0].Description;

				} else {
					$scope.currentPlayVideoTitle = '';
					$scope.description = '';
				}


				//for video upload fields flexible behaviour
				setTimeout(function () {
					$('body').on('click', function () {
						$('.new-playlist-url').removeClass('grow-input srink-input');
						$('.new-playlist-caption').removeClass('grow-input srink-input');
					});
					$('.new-playlist-url').on('click', function (e) {
						e.stopPropagation();
						if ($(window).width() > 767) {
							$('.new-playlist-url').removeClass('grow-input srink-input');
							$('.new-playlist-caption').removeClass('grow-input srink-input');
							$(this).addClass('grow-input');
							$(this).next().addClass('srink-input');
						}
					});
					$('.new-playlist-caption').on('click', function (e) {
						e.stopPropagation();
						if ($(window).width() > 767) {
							$('.new-playlist-url').removeClass('grow-input srink-input');
							$('.new-playlist-caption').removeClass('grow-input srink-input');
							$(this).addClass('grow-input');
							$(this).prev().addClass('srink-input');
						}
					});

				}, 500);
			};


			var playYouTubeVideoInUpload = function (url) {
				$('#videoPreviewIdURL').html('');
				if (url && url.indexOf("youtube.com") > -1) {
					$scope.VideoUrlYoutube = url;
					var videHtml = '<youtube-video video-url="VideoUrlYoutube"></youtube-video>';
					var element = $('#videoPreviewIdURL').html('').append(videHtml);
					$compile(element.contents())($scope);
				} else {
					$('#videoPreviewIdURL').html('');
				}
			};


			$scope.UploadProfileVideo = function () {

				//$scope.getVideoUrlList();
				if ($scope.listOfURL && $scope.listOfURL.length > 0) {
					if ($scope.listOfURL[0].IsUrl && $scope.listOfURL[0].FileUrl) {
						if ($scope.listOfURL[0].FileUrl.indexOf("youtube.com") > -1) {
							$scope.isUrlPreviewSection = true;
							$scope.isUploadPreviewSection = false;
							playYouTubeVideoInUpload($scope.listOfURL[0].FileUrl);
						} else {

							//new tab here
							//if (!$scope.isLoadListFirst) {
							//    window.open($scope.listOfURL[0].FileUrl, '_blank');
							//}

							$scope.isUrlPreviewSection = false;
							$scope.isUploadPreviewSection = false;
						}
					} else {
						if ($scope.listOfURL[0].FilePath && $scope.listOfURL[0].FilePath != "") {
							$scope.isUrlPreviewSection = false;
							$scope.isUploadPreviewSection = true;
							$("#videoPreviewId").html('');
							var videlem;
							var sourceMP4;
							var _tempVideoPath = "";
							_tempVideoPath = apiURL + "/Library/PlayVideo/" + $scope.listOfURL[0].FileGuid + "?access_token=" + localStorage._Token + "&t=" + (new Date()).getMilliseconds();
							videlem = document.createElement("video");
							videlem.controls = "true";
							//videlem.autoplay = "true";
							sourceMP4 = document.createElement("source");
							sourceMP4.type = "video/mp4";
							sourceMP4.src = _tempVideoPath;
							videlem.appendChild(sourceMP4);
							$("#videoPreviewId").append(videlem);
						}
					}
					$scope.currentPlayVideoTitle = $scope.listOfURL[0].FileTitle;
					$scope.description = $scope.listOfURL[0].Description;
				} else {
					$scope.currentPlayVideoTitle = '';
					$scope.description = '';
				}

				global.slideModalShow('#UploadProfileVideo', '.page-header', 'L');
				//for video upload fields flexible behaviour
				setTimeout(function () {
					$('body').on('click', function () {
						$('.new-playlist-url').removeClass('grow-input srink-input');
						$('.new-playlist-caption').removeClass('grow-input srink-input');
					});
					$('.new-playlist-url').on('click', function (e) {
						e.stopPropagation();
						if ($(window).width() > 767) {
							$('.new-playlist-url').removeClass('grow-input srink-input');
							$('.new-playlist-caption').removeClass('grow-input srink-input');
							$(this).addClass('grow-input');
							$(this).next().addClass('srink-input');
						}
					});
					$('.new-playlist-caption').on('click', function (e) {
						e.stopPropagation();
						if ($(window).width() > 767) {
							$('.new-playlist-url').removeClass('grow-input srink-input');
							$('.new-playlist-caption').removeClass('grow-input srink-input');
							$(this).addClass('grow-input');
							$(this).prev().addClass('srink-input');
						}
					});
				}, 500);
			};

			$scope.enableSectionUploadVideo = function () {
				$scope.isUploadVideoSection = true;
				$scope.isUrlVideosSection = false;
			};
			$scope.enableSectionVideoURL = function () {
				$scope.isUrlVideosSection = true;
				$scope.isUploadVideoSection = false;
				//if ($scope.listOfURL && $scope.listOfURL.length > 0) {
				//    playYouTubeVideo($scope.listOfURL[0].FileUrl);
				//}
			};
			$scope.saveVideoURL = function () {

				var saveToModel = {};
				saveToModel.UserLibraryId = 0;
				saveToModel.FileTitle = $scope.urlModel.FileTitle;
				saveToModel.FileUrl = $scope.urlModel.FileUrl;
				saveToModel.Description = $scope.urlModel.Description;
				saveToModel.SportsId = _sportsID;
				saveToModel.CategoryId = $scope.videoCategory.CategoryId;
				if ($scope.isCoach) {
					saveToModel.UserId = _userId;
					saveToModel.OrgId = _orgId;

				}

				if (_isParent) {
					saveToModel.UserId = _selectedChildUserId;
					saveToModel.SportsId = _selectedSportsId;
				}

				API.post("/Library/ProfileVideoLinkUpdate", JSON.stringify(saveToModel)).then(function (data) {

					$scope.urlModel = {};
					$scope.isLoadListFirst = false;
					$scope.getVideoUrlList();

					if ($scope.isCoach) {
						if (callBackFunction) {
							callBackFunction(_userId);
						}
					} else {

						if (callBackFunction) {
							callBackFunction();
						}
					}

				});
			};
			var currentPlayIndex = 0;
			$scope.previousPlay = function () {

				currentPlayIndex--;

				if (currentPlayIndex <= 0) {
					$('#PlayPrev1').hide();
					currentPlayIndex = 0;
				}

				if (currentPlayIndex >= 0) {
					$('#PlayNext1').show();
					$scope.playVideoInSlider($scope.listOfURL[currentPlayIndex], currentPlayIndex);
				}

			};
			var playYouTubeVideo = function (url) {
				$('#videoPreviewIdURL').html('');
				if (url && url.indexOf("youtube.com") > -1) {

					$scope.VideoUrlYoutube = url;

					var videHtml = '<youtube-video video-url="VideoUrlYoutube" player-vars="playerVars"></youtube-video>';
					var element = $('#videoPreviewIdURL').html('').append(videHtml);
					$compile(element.contents())($scope);
					$scope.playerVars = {
						autoplay: 1
					};

				} else {
					$('#videoPreviewIdURL').html('');
				}
			};

			var playYouTubeVideoEdit = function (url) {
				$('#videoPreviewEditIdURL').html('');
				if (url && url.indexOf("youtube.com") > -1) {

					$scope.VideoUrlYoutubeEdit = url;

					var videHtml = '<youtube-video video-url="VideoUrlYoutubeEdit" player-vars="playerVarsEdit"></youtube-video>';
					var element = $('#videoPreviewEditIdURL').html('').append(videHtml);
					$compile(element.contents())($scope);
					$scope.playerVarsEdit = {
						autoplay: 1
					};

				} else {
					$('#videoPreviewEditIdURL').html('');
				}
			};
			$scope.videoPreview = function (item, evt) {

				var noPreview = ' <div style="width: 100%; height: 100%; color: #fff; line-height: 410px;background-color:#000;text-align:center;"><h3 class="inline-block">No preview available !</h3></div>';

				if (item.IsUrl && item.FileUrl.indexOf("youtube.com") > -1) {
					$scope.isUrlPreviewSection = true;
					$scope.isUploadPreviewSection = false;
					$('#videoPreviewId').html("");
					playYouTubeVideo(item.FileUrl);
				} else {

					if (item.IsUrl) {
						window.open(item.FileUrl, '_blank');
						$('#videoPreviewIdURL').html("").append(noPreview);
						$("#videoPreviewId").html("").append(noPreview);
						// alert('third party video');
					}
					else if (item.FileType == "V") {

						$scope.isUrlPreviewSection = false;
						$scope.isUploadPreviewSection = true;
						$('#videoPreviewIdURL').html("");

						$("#videoPreviewId").html('');
						var videlem;// = '';
						var sourceMP4;
						var _tempVideoPath = "";

						_tempVideoPath = apiURL + "/Library/PlayVideo/" + item.FileGuid + "?access_token=" + localStorage._Token + "&t=" + (new Date()).getMilliseconds();
						videlem = document.createElement("video");
						videlem.controls = "true";
						videlem.autoplay = "true";
						sourceMP4 = document.createElement("source");
						sourceMP4.type = "video/mp4";
						sourceMP4.src = _tempVideoPath;
						videlem.appendChild(sourceMP4);
						$("#videoPreviewId").append(videlem);
					}
				}
				$('.new-playlist').removeClass('active-list');
				try {
					$(evt.currentTarget).parents('.new-playlist').addClass('active-list');
				}
				catch (e) {
					console.log(e);
				}
				$scope.currentPlayVideoTitle = item.FileTitle;
				$scope.description = item.Description;
			};

			$scope.videoPreviewEdit = function (item, evt) {
				var noPreview = ' <div style="width: 100%; height: 100%; color: #fff; line-height: 410px;background-color:#000;text-align:center;"><h3 class="inline-block">No preview available !</h3></div>';

				if (item.IsUrl && item.FileUrl.indexOf("youtube.com") > -1) {
					$scope.isUrlPreviewSection = true;
					$scope.isUploadPreviewSection = false;
					$('#videoPreviewEditId').html("");
					$('#videoPreviewEditIdURL').html('');
					playYouTubeVideoEdit(item.FileUrl);
				} else {

					if (item.IsUrl) {
						window.open(item.FileUrl, '_blank');
						$('#videoPreviewEditIdURL').html("").append(noPreview);
						$("#videoPreviewEditId").html("").append(noPreview);
						// alert('third party video');
					}
					else if (item.FileType == "V") {

						$scope.isUrlPreviewSection = false;
						$scope.isUploadPreviewSection = true;
						$('#videoPreviewEditIdURL').html("");

						$("#videoPreviewEditId").html('');
						var videlem;// = '';
						var sourceMP4;
						var _tempVideoPath = "";

						_tempVideoPath = apiURL + "/Library/PlayVideo/" + item.FileGuid + "?access_token=" + localStorage._Token + "&t=" + (new Date()).getMilliseconds();
						videlem = document.createElement("video");
						videlem.controls = "true";
						videlem.autoplay = "true";
						sourceMP4 = document.createElement("source");
						sourceMP4.type = "video/mp4";
						sourceMP4.src = _tempVideoPath;
						videlem.appendChild(sourceMP4);
						$("#videoPreviewEditId").append(videlem);
					}
				}
				$('.new-playlist').removeClass('active-list');
				try {
					$(evt.currentTarget).parents('.new-playlist').addClass('active-list');
				}
				catch (e) {
					console.log(e);
				}
				$scope.currentPlayVideoTitle = item.FileTitle;
				$scope.description = item.Description;
			};

			$scope.nextPlay = function () {

				currentPlayIndex++;
				if (currentPlayIndex == $scope.listOfURL.length) {
					$('#PlayNext1').hide();
					currentPlayIndex = $scope.listOfURL.length - 1;
				}
				if (currentPlayIndex <= $scope.listOfURL.length) {
					$('#PlayPrev1').show();
					$scope.playVideoInSlider($scope.listOfURL[currentPlayIndex], currentPlayIndex);
				}
			};


			$scope.$on('openVideoUploadSliderByCoach', function (evt, args, callBack) {
				callBackFunction = callBack;
				_userId = args.UserId;
				_editVideo = false;
				$scope.isUrlVideosSection = true;
				$scope.isUploadVideoSection = false;
				$scope.getVideoUrlList();
				getVideoCategory();
			});


			$scope.$on('EditVideoSliderFromCoach', function (evt, args, callBack) {
				callBackFunction = callBack;
				_userId = args.UserId;
				_editVideo = true;
				$scope.isUrlVideosSection = false;
				$scope.isUploadVideoSection = true;
				$scope.currentPlayVideoTitle = args.FileTitle;
				$scope.description = args.Description;
				$scope.uploadVideoTitle = args.FileTitle;
				$scope.uploadVideoDescription = args.Description;
				$scope.UserLibraryId = args.UserLibraryId;
				$scope.videoCategory.CategoryId = args.FileCategoryId;
				if (args.IsUrl) {
					if (args.FileUrl.indexOf("youtube.com") > -1) {

						$scope.isUrlPreviewSection = true;
						$scope.isUploadPreviewSection = false;
						$("#videoPreviewEditId").html("");
						playYouTubeVideoEdit(args.FileUrl);

					} else {
						$scope.isUrlPreviewSection = false;
						$scope.isUploadPreviewSection = false;
						$("#videoPreviewEditId").html("");
						$("#videoPreviewEditIdURL").html("");
					}

				} else {

					if (args.FileType && args.FileType == "V" && args.FileType != "") {
						$scope.isUrlPreviewSection = false;
						$scope.isUploadPreviewSection = true;

						$("#videoPreviewEditIdURL").html("");
						$("#videoPreviewEditId").html('');

						$timeout(function () {
							$scope.videoPreviewEdit(args);
						}, 500);
					}
				}
				getVideoCategory();
				global.slideModalShow('#EditProfileVideo', '.page-header', 'L');
			});



			$scope.$on('openVideoUploadSlider', function (event, args, callBack) {
				callBackFunction = callBack;
				_editVideo = false;
				$scope.isUrlVideosSection = true;
				$scope.isUploadVideoSection = false;
				$scope.getVideoUrlList();
				getVideoCategory();
			});

			$scope.UploadProfileVideoCloseBtn = function () {
				$("#videoPreviewId").html("");
				$("#videoPreviewIdURL").html("");
				global.slideModalShow('#UploadProfileVideo', '.page-header', 'L');
				$('#UploadProfileVideo.popupSlide').removeAttr('size')
				$scope.isLoadListFirst = true;
			};
			$('#UploadProfileVideoCompExp').click(function () {
				//slideExpand('#performanceCenter', '.page-header');
				global.slideModalMinMax('#UploadProfileVideo', '.page-header', 'L');

			});

			$scope.EditProfileVideoCloseBtn = function () {
				$("#videoPreviewEditId").html("");
				$("#videoPreviewEditIdURL").html("");
				global.slideModalShow('#EditProfileVideo', '.page-header', 'L');
				$('#EditProfileVideo.popupSlide').removeAttr('size');
				$scope.isLoadListFirst = true;
			};
			$('#EditProfileVideoCompExp').click(function () {
				global.slideModalMinMax('#EditProfileVideo', '.page-header', 'L');

			});

			var expandState = false;
			global.sliderResize();
		}]);
})(angular.module('PlayerProfileVideoUpload', []));