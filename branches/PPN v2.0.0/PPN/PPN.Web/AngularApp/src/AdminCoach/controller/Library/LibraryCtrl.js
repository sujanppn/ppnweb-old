
(function (module) {

    module.controller('LibraryCtrl', ['$scope', 'API',  '$upload', 'inform', 'blockUI','$http',
        function ($scope, API, $upload, inform, blockUI, $http) {

            var downloadBlockUI = blockUI.instances.get('downloadBlockUI');

            var _orgId = 0;

            if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
                _orgId = localStorage['_OrgId'];
            }

            $scope.listOfFiles = [];
            $scope.isFileList = false;

            var getLibraryList = function () {
                API.get('/Library/File').then(function (data) {
                    $scope.listOfFiles = data['Data'];
                    if ($scope.listOfFiles && $scope.listOfFiles.length > 0) {

                        $scope.isFileList = true;
                    }
                });
            }; getLibraryList();


            //var getLibraryFile = function () {
            //    var file = 2;
            //    API.get('/Library/File/' + file).then(function (data) {
            //      //  alert(JSON.stringify(data));
            //    });
            //}; getLibraryFile();


            $scope.uploadFile = function () {
                var file = $scope.myFile;
                console.log('file is ');
                console.dir(file);
                var uploadUrl = "/Library/SaveLibraryFile";
                fileUpload.uploadFileToUrl(file, uploadUrl);
            };
            $scope.CoachDocument = {
                DocumentPath: '',
                DocName: ''
            };

            $scope.onFileSelect = function ($files) {
                $scope.saveDocument = function () {
                    for (var i = 0; i < $files.length; i++) {
                        var $file = $files[i];
                        $scope.file = $files[i];
                        (function (index) {
                            $scope.upload[index] = $upload.upload({
                                url: apiURL + "/Library/SaveLibraryFile", // webapi url
                                method: "POST",
                                data: { fileUploadObj: $scope.CoachDocument },
                                file: $file
                            }).progress(function (evt) {
                                // get upload percentage
                                //console.log('percent: ' + parseInt(100.0 * evt.loaded / evt.total));
                            }).success(function (data, status, headers, config) {
                                $files.length = 0;
                                getLibraryList();
                                inform.add("Request successful!!", { "type": "success", "ttl": 3000 });
                            }).error(function (data, status, headers, config) {
                                console.log(data);
                                var html = '';
                                html += data + '<br/>';
                                inform.add(html, { "type": "danger", "ttl": 0, "html": true });
                            });
                        })(i);
                    }
                }

                $scope.abortUpload = function (index) {
                    $scope.upload[index].abort();
                }
            }


            $scope.downloadFile = function (guid) {

                $scope.ImageUrl(guid, guid);

            };


            $scope.ImageUrl = function (guid, filename) {
                downloadBlockUI.start('downloading....');
                $http({
                    method: 'GET',
                    cache: false,
                    url: apiURL + "/Library/DownloadUserLibraryFile/" + guid,
                    responseType: 'arraybuffer',
                    headers: {
                        'Content-Type': 'application/json; charset=utf-8'
                    }

                }).success(function (data, status) {
                    console.log(data);
                    var contentType = 'application/octet-stream';
                    var success = false;


                    try {

                        if (typeof Blob !== "function") {
                            console.log("Bob !function");
                        }
                        console.log(data);
                        var blob = new Blob([data], { type: contentType });
                        if (navigator.msSaveBlob)
                            navigator.msSaveBlob(blob, filename);
                        else {
                            // Try using other saveBlob implementations, if available
                            var saveBlob = navigator.webkitSaveBlob || navigator.mozSaveBlob || navigator.saveBlob;
                            if (saveBlob === undefined) throw "Not supported";
                            saveBlob(blob, filename);
                        }
                        downloadBlockUI.stop();
                        success = true;
                    } catch (ex) {
                        console.log("Method failed with the following exception:");
                        console.log(ex);
                        downloadBlockUI.stop();
                    }
                    if (!success) {

                        var urlCreator = window.URL || window.webkitURL || window.mozURL || window.msURL;
                        if (urlCreator) {
                            // Try to use a download link
                            var link = document.createElement('a');
                            if ('download' in link) {
                                // Try to simulate a click
                                try {
                                    // Prepare a  URL
                                    var blob = new Blob([data], { type: contentType });
                                    var url = urlCreator.createObjectURL(blob);
                                    link.setAttribute('href', url);
                                    // Set the download attribute (Supported in Chrome 14+ / Firefox 20+)
                                    link.setAttribute("download", filename);
                                    // Simulate clicking the download link
                                    var event = document.createEvent('MouseEvents');
                                    event.initMouseEvent('click', true, true, window, 1, 0, 0, 0, 0, false, false, false, false, 0, null);
                                    link.dispatchEvent(event);
                                    success = true;
                                    downloadBlockUI.stop();
                                } catch (ex) {
                                    console.log("Download link method with simulated click failed with the following exception msg:");
                                    console.log(ex);
                                    downloadBlockUI.stop();
                                }
                            }

                            if (!success) {

                                // Fallback to window.location method
                                try {
                                    var blob = new Blob([data.buffer], { type: 'application/zip' })
                                    var url = urlCreator.createObjectURL(blob);
                                    window.location = url;
                                    success = true;
                                    console.log('safari browser does not support download');

                                    var link = document.createElement('link');
                                    //link.rel = 'stylesheet';
                                    link.href = url;// window.URL.createObjectURL(blob);
                                    //document.body.appendChild(link);
                                    downloadBlockUI.stop();

                                } catch (ex) {
                                    console.log("Download link method with window.location failed with the following exception:");
                                    console.log(ex);
                                    downloadBlockUI.stop();
                                }
                            }

                        }
                    }
                    if (!success) {
                        // Fallback to window.open method
                        console.log("No methods worked for saving the arraybuffer, using last resort window.open");
                        downloadBlockUI.stop();
                        window.open(baseURL, '_blank', '');
                        //safari.self.tab.dispatchMessage("open_new_tab", url);
                    }


                }).error(function (data, status) {
                    console.log("Request failed with status: " + status);
                    downloadBlockUI.stop();
                });
            }


        }]);

})(angular.module('AdminCoachModuleSPA'));
