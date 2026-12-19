
(function (module) {
    module.controller('PlayerDocumentUploadCtrl', ['$scope', 'API',
        function ($scope, API) {

            var _sportsID = 0;
            var callBackFunction = null;
            $scope.isCoach = true;
            if (localStorage._UserType == 'Coach') {
                $scope.isCoach = true;
                if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
                    _sportsID = parseInt(localStorage._OrgSportsId);
                    $scope._sportsName = localStorage._OrgSportsName;
                }
            }
            var _orgId = 0;
            if (localStorage._OrgId && localStorage._OrgId != '0') {
                _orgId = localStorage._OrgId;
            }
            var _userId = 0;
            $scope.PerDocument = {
                UserDocId: '0',
                DocTypeId: '',
                DocSharedOrgs: [],
                DocumentPath: '',
                DocName: [],
                UserId: 0
            };
            var GetDocTypeList = function (isInit) {
                API.get("/DocType").then(function (data) {
                    $scope.DocumentTypeList = data;
                    if (isInit) {
                        $scope.PerDocument.DocTypeId = ($scope.DocumentTypeList.length > 0) ? $scope.DocumentTypeList[0].Id : '';
                    }
                });
            };
            var GetDocumentList = function () {
                API.get("/Profile/GetUserDocument" + "?userId=").then(function (data) {
                    $scope.DocumentList = data;
                });
            };
            GetDocTypeList();
            GetDocumentList();

            $scope.upload = [];

            $scope.onFileSelect = function ($files) {
                $scope.saveDocument = function () {
                    $scope.PerDocument.DocSharedOrgs = [];
                    $scope.PerDocument.DocSharedOrgs.push(_orgId);
                    for (var i = 0; i < $files.length; i++) {
                        var $file = $files[i];
                        $scope.file = $files[i];
                        $scope.PerDocument.DocName = $scope.file.name;
                        (function (index) {
                            //$scope.upload[index] = $upload.upload({
                            //    url: apiURL + "/Profile/UploadUserDocument", // webapi url
                            //    method: "POST",
                            //    data: { fileUploadObj: $scope.PerDocument },
                            //    file: $file
                            //}).progress(function (evt) {
                            //    // get upload percentage
                            //    console.log('percent: ' + parseInt(100.0 * evt.loaded / evt.total));
                            //}).success(function (data, status, headers, config) {
                            //    //$("#upload-doc").modal('hide');
                            //    inform.add("Request successful!!", { "type": "success", "ttl": 3000 });
                            //    global.slideModalShow('#PlayerDocumentUploadSlider', '.page-header', 'S');
                            //    $('#PlayerDocumentUploadSlider.popupSlide').removeAttr('size');
                            //    $scope.$emit('eventEmitedName', null);
                            //}).error(function (data, status, headers, config) {
                            //    console.log(JSON.stringify(data));
                            //    var html = '';
                            //    if (data && data['Message']) {
                            //        angular.forEach(data['Message'], function (item, key) {
                            //            html += item.Value + '<br/>';
                            //        });
                            //    } else {
                            //        html += data + '<br/>';
                            //    }
                            //    inform.add(html, { "type": "danger", "ttl": 0, "html": true });
                            //});


                            API.upload('/Profile/UploadUserDocument', $scope.PerDocument, $file).then(function (result) {
                                console.log(result);
                                global.slideModalShow('#PlayerDocumentUploadSlider', '.page-header', 'S');
                                $('#PlayerDocumentUploadSlider.popupSlide').removeAttr('size');
                                $scope.$emit('eventEmitedName', null);
                            }, error = function (data) {
                                console.log(data);
                            });

                        })(i);
                    }

                };
                $scope.abortUpload = function (index) {
                    $scope.upload[index].abort();
                };
            };
            $scope.$on('eventEmitedName', function (event, data) {
                $scope.onFileSelect(null);
                $scope.PerDocument.DocName = [];
                $scope.PerDocument.DocTypeId = '';
                angular.element(document.querySelector("#nameOfSelectedFileFromPublicProfile")).val("");
                $('nameOfSelectedFileFromPublicProfile').val(null);
            });

            $scope.PlayerDocumentUploadSliderCloseBtn = function () {
                global.slideModalShow('#PlayerDocumentUploadSlider', '.page-header', 'S');
                $('#PlayerDocumentUploadSlider.popupSlide').removeAttr('size')
            };

            $scope.$on('uploadDocumentSliderFromCoach', function (evt, args, callBack) {

                callBackFunction = callBack;
                _userId = args.UserId;
                $scope.PerDocument.UserId = _userId;
                global.slideModalShow('#PlayerDocumentUploadSlider', '.page-header', 'S');
            });

            var expandState = false;
            global.sliderResize();

        }]);

})(angular.module('PlayerDocumentUpload', []));