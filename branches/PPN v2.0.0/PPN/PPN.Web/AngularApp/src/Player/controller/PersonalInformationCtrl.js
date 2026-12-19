

(function (module) {

    module.controller('PersonalInformationCtrl', ['$scope', 'API', '$upload', 'FileReaderJS', 'blockUI', 'inform', '$timeout', '$window', '$compile', 'localStorageService',
        '$location',
        function ($scope, API, $upload, FileReaderJS, blockUI, inform, $timeout, $window, $compile, localStorageService, $location) {

        var setYoutubeVideosAndVideos = function () {
            $('.youtubeCarouselSlider').carouFredSel({
                responsive: true,
                width: '100%',
                height: 80,
                auto: false,
                mousewheel: false,
                prev: '#prev1',
                next: '#next1',
                pagination: "#profileVideoSliderPager",
                swipe: {
                    onMouse: false,
                    onTouch: true
                },
                items: {
                    width: 60,
                    visible: {
                        min: 2,
                        max: 4
                    }
                },
                scroll: {
                    pauseOnHover: true,
                    duration: 1000// set the time of the scroll animation.
                }
            });

            $('.fancybox-media').attr('rel', 'media-gallery').fancybox({
                openEffect: 'none',
                closeEffect: 'none',
                prevEffect: 'none',
                nextEffect: 'none',
                arrows: false,
                helpers: {
                    media: {},
                    buttons: {}
                }
            });

        };
        var isCoach = localStorage._UserType === 'Coach';

        $scope._availableModel = {
            AvailableDate: moment(new Date()).format("MM/DD/YYYY")
        };

        $scope.isShowAddButton = true;

        $window.document.title = "Profile";
        var userTimezone = new Date().getTimezoneOffset() * (-1);

        var _sportsID = 0;
        $scope._sportsName = '';
        if (localStorage['_SelectedSportsId'] && localStorage['_SelectedSportsId'] !== '0') {
            _sportsID = localStorage['_SelectedSportsId'];
            $scope._sportsName = localStorage['_SelectedSportsName'];
        }

        var path = $location.search();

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
            _selectedSportsId = localStorage['_SelectedSportsId'];

        }
        $scope.PerInfo = {
            FirstName: '',
            LastName: '',
            Email: '',
            UserProfileImage: '',
            Gender: '',
            Ethnicity: '',
            DateOfBirth: '',
            SportsId: '1',
            AvailableId: '',
            Availability: '',
            UnAvailabilityNote: '',
            AvailableState: '',
            DailyCalorieTarget: 800,
            PhoneNumber: '',
            CellNumber: null,
            HeightFeet: 0,
            HeightInch: 0,
            Weight: 0,
            WeightUnit: '10',
            ParentEmail1: '',
            ParentEmail2: '',
            HighSchoolGraduation: '',
            SportsName: '',
            EthnicityName: '',
            City: '',
            StateId: '',
            CountryId: '',
            UserId: 0,
            NCAANumber: '',
            LacrosseNumber: '',
            FacebookURL: '',
            InstagramURL: '',
            TwitterURL: '',
            ShowEvaluation : ''
            //AvailableState: '',
            // UnAvailabilityNote:''
        };
        $scope.StateNotes = {}

        $scope._newNote = {
            AvailabilityId: '',
            StartDate: '',
            EndDate: '',
            Note: ''
        };

        $scope.status = "";
        $scope._statusText = '';
        $scope.BMI = '0.0';
        $scope.mode = '';
        $scope.upload = [];

        var UserAbsence = {};

        $scope.urlModel = {};

        $scope.ListOfGuardians = [];

        var lbsUnitId = 0;

        var d = new Date();
        var retriveDateFormate = (d.getMonth() + 1) + "/" + d.getDate() + "/" + d.getFullYear();
        var Today = moment(retriveDateFormate).format("MM/DD/YYYY");


        var GetEthnicityList = function (isTrue) {
            API.get("/Values/GetEthnicity").then(function (data) {

                $scope.EthnicityList = data;
                if (isTrue) {
                    $scope.PerInfo.Ethnicity = ($scope.EthnicityList.length > 0) ? $scope.EthnicityList[0].Id : '';
                }
                if ($scope.EthnicityList && $scope.EthnicityList.length) {
                    $scope.PerInfo.EthnicityName = global.getMatchedPropertyByProperty($scope.EthnicityList, "Id", $scope.PerInfo.Ethnicity, "Value");
                }
            });
        };

        var getMesurementUnit = function () {
            API.get("/Measurement/GetUnitsByType/Weight").then(function (data) {

                $scope.GetMeasurementList = data;
                //$scope.PerInfo.WeightUnit = ($scope.GetMeasurementList.length > 0) ? $scope.GetMeasurementList[0].Id : '';

                if (data && data.length > 0) {
                    for (var i = 0; i < data.length; i++) {
                        if (data[i].Value == 'lbs') {
                            lbsUnitId = data[i].Id;
                            $scope.PerInfo.WeightUnit = lbsUnitId;
                        }
                    }
                }

            });
        }; getMesurementUnit();

        $scope.uploadVideoModel = {
            Title: ''
        };

        $scope.currentPlayVideoTitle = '';
        $scope.description = '';

        var caclBMI = function () {

            //calcbmi.com
            if ($scope.PerInfo.HeightFeet != 0 && $scope.PerInfo.Weight != 0) {

                if ($scope.PerInfo.HeightInch == '') {
                    $scope.PerInfo.HeightInch = 0;
                }
                $scope.feetToInch = $scope.PerInfo.HeightFeet * 12;
                $scope.totalInch = parseInt($scope.feetToInch, 10) + parseInt($scope.PerInfo.HeightInch, 10);
                $scope.squreInch = parseInt($scope.totalInch) * parseInt($scope.totalInch);

                if ($scope.PerInfo.WeightUnit == 7) {
                    $scope.BMI = ((parseFloat(($scope.PerInfo.Weight) * 2.20462) * 703) / parseInt($scope.squreInch));
                }
                else if ($scope.PerInfo.WeightUnit == 10) {
                    $scope.BMI = ((parseFloat($scope.PerInfo.Weight) * 703) / parseInt($scope.squreInch));
                }
            }
            else {
                $scope.BMI = '0.0';
            }

        };

        $scope.calculateBmi = function () {
            caclBMI();
        };

        var LastUnit;

        //$scope.calculateBmi111 = function () {
        //    if ($scope.PerInfo.WeightUnit == 7 && LastUnit != 7) {
        //        $scope.PerInfo.Weight = $scope.PerInfo.Weight / 2.20462;
        //        LastUnit = 7;
        //    }
        //    //Lbs
        //    if ($scope.PerInfo.WeightUnit == 10 && LastUnit != 10) {
        //        $scope.PerInfo.Weight = $scope.PerInfo.Weight * 2.20462;
        //        LastUnit = 10;
        //    };
        //    caclBMI();
        //};

        var getSportsList = function () {
            $scope.GetSportList = [];

            try {
                $scope.GetSportList = JSON.parse(localStorage._PlayerSports);
            } catch (e) {
            }
            if (_isParent) {
                try {
                    $scope.GetSportList = [];
                    $scope.GetSportList = JSON.parse(localStorage._SportsList);
                } catch (e) {
                }
            }
        };
        getSportsList();



        var AvailableList = function () {
            API.get("/AvailableState").then(function (data) {
                $scope.GetAvailableList = data;

                //if (isTrue) {
                //    $scope.PerInfo.AvailableId = ($scope.GetAvailableList.length > 0) ? $scope.GetAvailableList[0].Id : '';
                //}            
            });
        }

        var getPlayerProfile = function () {
            //API.get("/Profile/GetPublicProfile?sportsId=" + _sportsID, { ShowLoader: true }).then(function (data) {

            var url = "/Profile/PlayerPublicProfile?sportsId=" + _sportsID + '&userTimezone=' + global.userTimezoneOffset;
            if (_isParent) {
                url = "/Profile/PlayerPublicProfile?sportsId=" + _selectedSportsId + '&userTimezone=' + global.userTimezoneOffset + '&userId=' + _selectedChildUserId;
            }

            API.get(url, { ShowLoader: true }).then(function (data) {
                data = data.Data;
                getMesurementUnit();
                if (data != null && data != undefined) {
                    $scope.PerInfo = data;
                    $scope.PerInfo.Email = data.UserEmail;
                    $scope.PerInfo.Guardians = [];
                    $scope.PerInfo.Guardians = data.Guardian;
                    $scope.PerInfo.Ethnicity = data.EthnicityId;
                    $scope.PerInfo.DateOfBirth = data.BirthDate;
                    $scope.PerInfo.HighSchoolGraduation = data.GraduationYear;

                    if ($scope.GetSportList) {
                        $scope.PerInfo.SportsName = global.getMatchedPropertyByProperty($scope.GetSportList, "SportsId", $scope.PerInfo.SportsId, "SportsName");
                    }
                    if (!data.WeightUnit) {
                        $scope.PerInfo.WeightUnit = 10;
                    }

                    if (!$scope.PerInfo.CountryId) {
                        $scope.PerInfo.CountryId = 1;
                    }

                    $scope.getStatesByCountryId();

                    $scope.ListOfGuardians = [];
                    if (data.Guardians && data.Guardians.length > 0) {
                        $scope.ListOfGuardians = data.Guardians;
                    }
                    caclBMI();
                    if (data.UserAbsence != null) {
                        $scope._newNote = {};
                        angular.copy(data.UserAbsence, $scope._newNote);
                    }
                    var tempDOB = $scope.PerInfo.DateOfBirth;
                    $scope.PerInfo.DateOfBirth = moment.utc(tempDOB).format('MM/DD/YYYY');//moment(tempDOB).format('MM/DD/YYYY');

                    if ($scope.PerInfo.UserProfileImage != null && $scope.PerInfo.UserProfileImage != '') {

                        $scope.UserProfileImage = $scope.PerInfo.UserProfileImage + '?' + (new Date).toString();
                        localStorage._ProfileImage = $scope.UserProfileImage;
                        $("#nav-user-photo").attr('src', localStorage._ProfileImage);
                    }
                    else {
                        $scope.PerInfo.UserProfileImage = baseURL + '/Content/images/dummy-profile-img.png';
                    }
                    GetEthnicityList(false);
                    StatusSwitch();
                    $scope.getVideoUrlList();
                }
                else {
                    $scope.playVideoHideShow = true;
                    GetEthnicityList(true);
                }
            });
        };
        getPlayerProfile();

        $scope.callgetUserInfoFun = function () {
            getPlayerProfile();
        };

        //sGet State By Country ID
        $scope.getStatesByCountryId = function () {
            if ($scope.PerInfo.CountryId) {
                API.get("/Values/GetState/" + $scope.PerInfo.CountryId, { ShowLoader: true }).then(function (data) {
                    $scope.StateList = data;
                });
            }
        }

        $scope.isUrlPreviewSection = true;
        $scope.isUrlVideosSection = true;

        $scope.playIndex = 0;
        $scope.listOfURL = [];
        $scope.videoListWithThumb = [];

        //$scope.set2 = function (yurl) {
        //    var thumb = getParameterByName(yurl, 'v'),
        //      url = 'http://img.youtube.com/vi/' + thumb + '/default.jpg';
        //    // this.thumb = url         
        //    return url;
        //}
        //function getParameterByName(url, name) {
        //    name = name.replace(/[\[]/, "\\[").replace(/[\]]/, "\\]");
        //    var regex = new RegExp("[\\?&]" + name + "=([^&#]*)"),
        //      results = regex.exec(url);
        //    return results === null ? "" : decodeURIComponent(results[1].replace(/\+/g, " "));
        //}

        $scope.getVideoUrlList = function () {
            API.get("/Library/GetMyProfileVideos/" + _sportsID).then(function (data) {

                $scope.listOfURL = data['Data'];

                $scope.videoListWithThumb = data['Data'];

                function set2(yurl, index) {

                    if (yurl && yurl.indexOf('youtube.com') > -1) {

                        var name = '';
                        var url = ''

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


                $timeout(function () {
                    setYoutubeVideosAndVideos();
                }, 500);

            });
        };


        var getVideoUrlListAndPlay = function () {

            API.get("/Library/GetMyProfileVideos").then(function (data) {
                $scope.listOfURL = [];
                $scope.listOfURL = data['Data'];

                if ($scope.listOfURL && $scope.listOfURL.length > 0) {

                    if ($scope.listOfURL[0].IsUrl && $scope.listOfURL[0].FileUrl) {
                        if ($scope.listOfURL[0].FileUrl.indexOf("youtube.com") > -1) {

                            $scope.isUrlPreviewSection = true;
                            $scope.isUploadPreviewSection = false;
                            $("#videoPreviewId").html("");

                            playYouTubeVideo($scope.listOfURL[0].FileUrl);

                        } else {
                            //new tab here
                            window.open($scope.listOfURL[0].FileUrl, '_blank');
                        }

                    } else {

                        if ($scope.listOfURL[0].Path && $scope.listOfURL[0].Path != "") {

                            $scope.isUrlPreviewSection = false;
                            $scope.isUploadPreviewSection = true;
                            $("#videoPreviewIdURL").html("");

                            $("#videoPreviewId").html('');
                            var videlem;// = '';
                            var sourceMP4;
                            var _tempVideoPath = "";
                            _tempVideoPath = apiURL + "/Library/PlayVideo/" + $scope.listOfURL[0].FileGuid + "?access_token=" + localStorage._Token + "&t=" + (new Date()).getMilliseconds();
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
                    $scope.currentPlayVideoTitle = $scope.listOfURL[0].FileTitle;
                    $scope.description = $scope.listOfURL[0].Description;
                }

            });

        };


        // sports dominant catch on emit
        $scope.dominantSideList = [];
        $scope.$on('UpdatePlayerDominantSides', function (event, data) {
            $scope.dominantSideList = data;
        });

        $scope.CancleClick = function () {
            $scope.PerInfo.AvailableState = "";
        }

        var roloadVideo = function () {
            API.get("/Profile/GetBasicInitialInfo", { ShowLoader: true }).then(function (data) {

                if (data != null && data != undefined) {
                    $scope.PerInfo = data;
                    SetUrlAndVideoDisplay();
                }
            });
        };

        var reloadUploadedVideo = function () {
            API.get("/Profile/GetBasicInitialInfo", { ShowLoader: true }).then(function (data) {

                if (data && data != null && data != undefined) {
                    $scope.PerInfo = data;
                }
            });
        };

        $scope.playerVars = {};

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

        $scope.modelErrors = [];
        $scope.UserProfileImage = baseURL + '/Content/images/dummy-profile-img.png';
        $scope.myCroppedImage = '';
        $scope.UploadImage = function () {

            if ($scope.myCroppedImage != '' && $scope.myCroppedImage.length > 5000) {

                $scope.UserProfileImage2 = $scope.myCroppedImage;
            }
            global.slideModalShow('#uploadImageSlider', '.page-header', 'S');
            //if ($scope.myCroppedImage != '') {
            //    $scope.UserProfileImage = $scope.myCroppedImage;
            //}
        }

        $('input[type=file]#fileInput').on('change', function (evt) {
            var file = evt.currentTarget.files[0];

            if (window.FileReader) {

                var reader = new FileReader();
                reader.onload = function (evt) {
                    $scope.$apply(function ($scope) {
                        $scope.myImage = evt.target.result;
                    });
                };

                reader.readAsDataURL(file);
            }
            else {
                //For safari and lower browsers
                FileReaderJS.convertToBase64String($upload, file, $scope, 'myImage');
            }
        });

        $scope.UploadProfileVideo = function () {
            //console.log(3);
            $scope.$broadcast('openVideoUploadSlider', {});
        }

        $scope.UploadProfileImage = function () {
            $scope.$broadcast('uploadImageSlider', {});
        };

        var expandState = false;

        //----section multiple URL from Player--



        $scope.videoPreview = function (item) {

            if (item.IsUrl && item.FileUrl.indexOf("youtube.com") > -1) {

                $scope.isUrlPreviewSection = true;
                $scope.isUploadPreviewSection = false;
                $('#videoPreviewId').html("");

                playYouTubeVideo(item.FileUrl);

            } else {

                if (item.IsUrl) {
                    window.open(item.FileUrl, '_blank');
                }

                if (item.FileType == "V") {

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
            $scope.currentPlayVideoTitle = item.FileTitle;
            $scope.description = item.Description;
        };

        $scope.enableSectionUploadVideo = function () {
            $scope.isUploadVideoSection = true;
            $scope.isUrlVideosSection = false;
        };

        //----end section multiple URL from Player--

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

            API.post("/Library/ProfileVideoLinkUpdate", JSON.stringify(saveToModel)).then(function (data) {
                console.log(data);
                $scope.urlModel = {};
                $scope.getVideoUrlList();
            });
        };

        $scope.deleteLibraryFiles = function (item) {
            if (confirm('Are you sure want to delete?')) {
                API.delete('/Library/DeleteLibraryFiles/' + item.UserLibraryId).then(function () {
                    $scope.getVideoUrlList();
                });
            }
        }
        $scope.UploadProfileVideoCloseBtn = function () {
            $("#videoPreviewId").html("");
            $("#videoPreviewIdURL").html("");
            global.slideModalShow('#UploadProfileVideo', '.page-header', 'L');
            $('#UploadProfileVideo.popupSlide').removeAttr('size');
        };
        $('#UploadProfileVideoCompExp').click(function () {
            //slideExpand('#performanceCenter', '.page-header');
            global.slideModalMinMax('#UploadProfileVideo', '.page-header', 'L');
        });
        //Add new sports info (changes)
        $scope.addNewSportsInfo = function () {
            //tweak :D
            $("#panelbar").data("kendoPanelBar").expand("#sportsinformation").select("#sportsinformation");
            $scope.$broadcast('newSportsSetup');
        };
        $('.popupSlideBody').enscroll({
            showOnHover: true,
            verticalTrackClass: 'track',
            verticalHandleClass: 'handle'
        });
        $scope.uploadVideoTitle = "";
        $scope.uploadVideoDescription = "";
        ///file upload
        $scope._videoConfig = {
            async: {
                saveUrl: apiURL + "/Library/SaveProfileVideo",
                autoUpload: false,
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
                if (e.files[0].size > 5242880) {
                    e.preventDefault();
                    alert('Video size limit is 5MB only');
                }
            },
            success: function (res) {
                $scope.getVideoUrlList();
                $scope.uploadVideoTitle = "";
                $scope.uploadVideoDescription = "";
                inform.add("Request successful!!", { "type": "success", "ttl": 3000 });
                $scope.$apply();
            },
            upload: function (e) {
                e.data = {
                    FileTitle: $scope.uploadVideoTitle,
                    Description: $scope.uploadVideoDescription
                };
                var xhr = e.XMLHttpRequest;
                xhr.addEventListener("readystatechange", function (e) {
                    if (xhr.readyState == 1 /* OPENED */) {
                        xhr.setRequestHeader('Authorization', "bearer " + localStorage._Token);
                    }
                });
            },
            multiple: false,
            files: []
        };
        $scope.isYoutubeUrlVideo = false;
        $scope.isUploadVideo = false;
        var currentPlayIndex = 0;
        $scope.playVideoInSlider = function (item, index) {
            currentPlayIndex = index;
            if (item && item.IsUrl) {
                if (item.FileUrl && item.FileUrl.indexOf("youtube.com") > -1) {

                    $scope.isUploadVideo = false;
                    $scope.isYoutubeUrlVideo = true;
                    $("#playVideoPreviewId").html("");

                    $scope.VideoUrlYoutube = item.FileUrl;
                    var videHtml = '<youtube-video video-url="VideoUrlYoutube" player-vars="playerVars"></youtube-video>';
                    var element = $('#playVideoPreviewIdURL').html('').append(videHtml);
                    $compile(element.contents())($scope);
                    $scope.playerVars = {
                        autoplay: 1
                    };

                } else {
                    window.open(item.FileUrl, '_blank');
                }
            } else {
                if (item && item.FilePath && item.FilePath != '') {
                    $scope.isUploadVideo = true;
                    $scope.isYoutubeUrlVideo = false;
                    $('#playVideoPreviewIdURL').html("");

                    $("#playVideoPreviewId").html("");
                    var videlem;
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
                    $("#playVideoPreviewId").append(videlem);
                }
            }
            if (item) {
                $scope.currentPlayVideoTitle = item.FileTitle;
                $scope.description = item.Description;
            }
        };
        $scope.openPlayVideoSlider = function () {
            $scope.$broadcast('playProfileVideo', {});
        };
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

        $scope.ProfileVideoPlaySliderCloseBtn = function () {
            $("#playVideoPreviewId").html("");
            $('#playVideoPreviewIdURL').html("");
            global.slideModalShow('#ProfileVideoPlaySlider', '.page-header', 'S');
        }

        $scope.ProfileVideoPlaySliderCompExp = function () {
            global.slideModalMinMax('#ProfileVideoPlaySlider', '.page-header');
        };

        $scope.ReturnEndDate = '';

        function StatusSwitch() {
            if ($scope.PerInfo.UserUnavailable == null || $scope.PerInfo.UserUnavailable.AvailState == '' || $scope.PerInfo.UserUnavailable.AvailState == "Available") {
                $scope.ReturnEndDate = '';
                $scope.PerInfo.AvailableState = '';
                $scope.mode = "Available";
                if ($scope.PerInfo.UserUnavailable != null && $scope.PerInfo.UserUnavailable.AvailState != '') {
                    $scope.mode = $scope.PerInfo.UserUnavailable.AvailState;
                }
                $("#note-div").hide();
                $("#statusname").html();
            }
            else {
                $scope.PerInfo.AvailableState = '';
                if ($scope.PerInfo.UserUnavailable.AvailStateLookupName == 'injured') {
                    $scope.PerInfo.AvailableState = "( " + $scope.PerInfo.UserUnavailable.InjuryStatusName + " ," + $scope.PerInfo.UserUnavailable.InjuryTypeName + " )";
                }
                var rDate = $scope.PerInfo.UserUnavailable.ToDate;
                $scope.PerInfo.UnAvailabilityNote = $scope.PerInfo.UserUnavailable.Remarks;
                var omitTime = moment.utc(rDate).format('MM/DD/YYYY');
                $scope.ReturnEndDate = "Expected Return Date : " + omitTime;
                $scope.mode = $scope.PerInfo.UserUnavailable.AvailState;
                $("#note-div").show();
            }
        }
        $scope.showStatus = false;
        $scope.makePrimaryVideo = function (item) {
            API.get("/Library/SetProfilePrimaryVideo/" + item.UserLibraryId).then(function (data) {
                $scope.getVideoUrlList();
                getVideoUrlListAndPlay();
                $scope.videoPreview(item);
            });
        };
        $scope.AvailableChange = function () {
            //console.log(isCoach);
            //if (isCoach) {
            //}

            $scope.$broadcast('playerOpenChangeAvailableStatusSlider', $scope.PerInfo.UserUnavailable);

        };

        $scope.MakeUserAvailableSliderCloseBtn = function () {
            global.slideModalShow('#MakeUserAvailableSlider', '.page-header', 'S');
            $('#MakeUserAvailableSlider.popupSlide').removeAttr('size');
        };

        var closeForm = function () {
            $scope.modelErrors = [];
            $scope.PerInfo.UnAvailabilityNote = '';
            $scope.PerInfo.AvailableId = 0;
        };

        $scope.SummitPerInfo = function () {
            $scope.modelErrors = [];
            var isModelValid = true;
            var errHtml = "";

            if (!$scope.PerInfo.StateId || $scope.PerInfo.StateId === '0') {
                errHtml += "<p>State address is required.</p>"
                isModelValid = false;
            }

            if (!$scope.PerInfo.City) {
                errHtml += "<p>City address is required.</p>"
                isModelValid = false;
            }

            if (isModelValid !== true) {
                //show error msg
                inform.add(errHtml, { "type": "danger", "ttl": 3000, "html": true });
                return;
            }

            if ($scope.UserProfileImage2 && $scope.UserProfileImage2.length > 500) {
                $scope.PerInfo.UserProfileImage = $scope.UserProfileImage2.substring($scope.UserProfileImage2.indexOf('base64') + 7);
            }
            else {
                $scope.PerInfo.UserProfileImage = '';
            }
            if ($scope.PerInfo.Weight > 5000) {
                $scope.PerInfo.Weight = 5000;
            }
            if ($scope.PerInfo.HeightFeet > 7 || $scope.PerInfo.HeightInch > 11) {
                $scope.PerInfo.HeightFeet = 7;
                $scope.PerInfo.HeightInch = 0;
            }
            if ($scope.PerInfo.PhoneNumber) {
                $scope.PerInfo.PhoneNumber = global.removeSpecialCharsFromNumber($scope.PerInfo.PhoneNumber);
            }

            if ($scope.PerInfo.Ethnicity == 0 || $scope.PerInfo.Ethnicity == '0') {
                $scope.PerInfo.Ethnicity = '';
            }

            if (_isParent) {
                $scope.PerInfo.UserId = _selectedChildUserId;
            }

            if (isModelValid) {
                API.post("/Profile/SaveInitialProfile", JSON.stringify($scope.PerInfo)).then(function (data) {
                    if ($scope.myCroppedImage && $scope.myCroppedImage.length > 500) {
                        localStorage._ProfileImage = $scope.myCroppedImage + + '?dt=' + (new Date).getTime().toString();
                    }
                    getPlayerProfile();
                    global.slideModalShow('#PersonalInformation', '.page-header');
                    $('#PersonalInformation.popupSlide').removeAttr('size');
                });
            }
        }

        $scope.$watch('PerInfo.Gender', function (newVal, oldVal) {
            if (newVal === 'M') {
                $('.female').removeClass('female1');

                $('.male').addClass('male1');
            }
            else {
                $('.male').removeClass('male1');
                $('.female').addClass('female1');
            }
        });

        ////Edit Personal Information Slider Open
        $scope.OpenEditPersonalInformationSlider = function () {
            $scope.UserProfileImage2 = $scope.UserProfileImage;
            global.slideModalShow('#PersonalInformation', '.page-header');
        }

        $("#PersonalInformationCloseBtn").click(function (e) {
            global.slideModalShow('#PersonalInformation', '.page-header');
            $('#PersonalInformation.popupSlide').removeAttr('size');
        });

        $('#PersonalInformationCompExp').click(function () {
            //slideExpand('#performanceCenter', '.page-header');
            global.slideModalMinMax('#PersonalInformation', '.page-header');
        });


        $("#uploadPreviewSliderCloseBtn").click(function (e) {
            global.slideModalShow('#uploadPreviewSlider', '.page-header', 'M');
            $('#uploadPreviewSlider.popupSlide').removeAttr('size');
        });

        $('#uploadPreviewSliderCompExp').click(function () {
            global.slideModalMinMax('#uploadPreviewSlider', '.page-header', 'M');
        });

        $("#DocumentEditSliderCloseBtn").click(function (e) {
            global.slideModalShow('#DocumentEditSlider', '.page-header', 'M');
            $('#DocumentEditSlider.popupSlide').removeAttr('size');
        });

        $('#DocumentEditSliderCompExp').click(function () {
            global.slideModalMinMax('#DocumentEditSlider', '.page-header', 'M');
        });

        $("#DocumentUploadSliderCloseBtn").click(function (e) {
            global.slideModalShow('#DocumentUploadSlider', '.page-header', 'M');
            $('#DocumentUploadSlider.popupSlide').removeAttr('size');
        });
        $('#DocumentUploadSliderCompExp').click(function () {
            global.slideModalMinMax('#DocumentUploadSlider', '.page-header', 'M');
        });
        $scope.openUploadImageSlider = function () {
            $scope.myImage = ''
            $scope.myCroppedImage = ' ';
            global.slideModalShow('#uploadImageSlider', '.page-header', 'S');
			$("#fileInput").replaceWith($("#fileInput").val('').clone(true));
			angular.element(document.querySelector("#nameOfSelectedFile")).val("");
			$('nameOfSelectedFile').val(null);
        };

        $scope.uploadImageSliderCompExp = function () {
            global.slideModalMinMax('#uploadImageSlider', '.page-header', 'S');
        }

        $scope.uploadImageSliderCloseBtn = function () {
            global.slideModalShow('#uploadImageSlider', '.page-header', 'S');
        }

        global.sliderResize();

        //Profile completion report
        $scope._pcr = [];
        var getProfileCompletionReport = function () {
            API.get("/Profile/GetPlayerProfileCompletionReport").then(function (data) {
                if (data.Data.ProfileWeightageResult && data.Data.ProfileWeightageResult.length) {
                    $scope._pcr = data.Data.ProfileWeightageResult.filter(function (o) { return o.CompletedPercent <= 0; });
                }
            });
        }
        getProfileCompletionReport();

        var profileEditTypes = ['profileimage', 'height', 'weight'];
        var accordianOpenTypes = ['sportsbiography', 'familyinformation', 'address', 'documents', 'academicinfo'];


        var handleProfileFillups = function (lookupname) {
            if (profileEditTypes.indexOf(lookupname) > -1) {
                $scope.OpenEditPersonalInformationSlider();
            }
            else if (accordianOpenTypes.indexOf(lookupname) > -1) {
                //$('.' + lookupname).addClass("active");
                var panelBar = $("#panelbar").data("kendoPanelBar");
                panelBar.expand("#" + lookupname).select("#" + lookupname);
            }
        }
        
        if (path && path.fillups) {
            handleProfileFillups(path.fillups);
        }
        
    }]);
    
})(angular.module('PlayerModuleSPA'));