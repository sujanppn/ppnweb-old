
(function (module) {
    module.controller('PartnerCtrl', ['$scope', 'API', '$window', '$timeout', '$filter', '$location', 'blockUI', 'CommonLookupService', '$upload', 'inform','$route', function ($scope, API, $window, $timeout, $filter, $location, blockUI, CommonLookupService, $upload, inform, $route) {

        $window.document.title = "Partners";

        var _userId = 0;
        if (localStorage['_UserId'] && localStorage['_UserId'] !== '0') {
            _userId = localStorage['_UserId'];
        }
        var _orgId = 0;
        if (localStorage['_OrgId'] && localStorage['_OrgId'] !== '0') {
            _orgId = localStorage['_OrgId'];
        }
        var _sportsID = 0;
        if (localStorage._OrgSportsId && localStorage._OrgSportsId !== '0') {
            _sportsID = localStorage._OrgSportsId;
        }

        var _seasonID = 0;
        if (localStorage._OrgSeasonId && localStorage._OrgSeasonId !== '0') {
            _seasonID = localStorage._OrgSeasonId;
        }

        $scope._orgLogo = '';
        if (localStorage._UserType == 'Coach') {
            $scope._orgLogo = apiBaseURL + localStorage._OrgLogo;
        }

        $scope.isCoach = localStorage._UserType == "Coach" ? true : false;

        if (localStorage._UserType == "Coach") {
            $scope.showAttachFileOption = true;
        }
        else {
            $scope.showAttachFileOption = false;
        }

        $scope.kendoEditorTools = [
            'formatting',
            'bold',
            'italic',
            'underline',
            'justifyleft',
            'justifyCenter',
            'justifyRight',
            'justifyFull',
            'insertUnorderedList',
            'insertOrderedList',
            'indent',
            'outdent',
            'insertHyperlink',
            'insertImage',
            'createTable',
            'foreColor',
            'backColor',

        ];

        $scope._newMsg = {};

        $scope.selectedPartnerEmail = "";

        $scope._newMsg = {
            ToPartnerEmail :'',
            SelectedPartnerId:'',
            Subject: '',
            Text: '',
            MessageState: 'N',
            ParentId: '',
            PrivateMessageGuid: ''
        };
        if (localStorage._UserType == "Coach") {
            $scope._newMsg.OrganizationId = _orgId;
        }

        $scope._search = {};

        $scope.partnersGridOptions = {
            dataSource: {
                schema: {
                    data: function (data) {
                        return data || [];

                    }
                },
                transport: {
                    read: function (e) {

                        var dir = "asc";
                        var field = "";
                        if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                            field = e.data.sort[0].field;
                            dir = e.data.sort[0].dir;
                        }

                        API.getWithParams('/organization/PartnerList').then(function (data) {

                            if (data !== undefined && data !== null) {
                                e.success(data["Data"]);
                            }

                        }, function (err) {
                            console.log(err);
                        });
                    }
                },
                pageSize: 25,
                serverPaging: true,
                serverSorting: true
            },
            rowTemplate: kendo.template($("#partnerRowTemplate").html()),
            sortable: true,
            pageable: {
                pageSize: 25,
                pageSizes: [25, 50, 75, 100],
                refresh: true,
                messages: {
                    itemsPerPage: ""
                }
            },
            columns: [
                {
                    title: "Name",
                    field: "Name",
                    width: 80

                }, {
                    title: "Description",
                    field: "Description",
                    width: 400

                },
                {
                    title: "Phone",
                    width: 60
                },
                {
                    title: "Email",
                    width: 120
                },
                {
                    title: "URL",
                    width: 120
                }
            ]
        };

        $scope._showDetailFlag = false;
       
        function composeTabClick() {
           
            $(".clickherePartnersList").hide();
            $(".clickhereComposeBox").show();
            $scope._showDetailFlag = false;
        };
      
        $scope.openComposeMsgTab = function (selectedEmail, selectedPartnerId) {
            $scope._newMsg.ToPartnerEmail = selectedEmail;
            $scope.selectedPartnerEmail = selectedEmail;

            $scope._newMsg.SelectedPartnerId = selectedPartnerId;

            composeTabClick();
        };

        $scope.openPartnerTab = function () {
            $route.reload();
        };

        //Send Message
        $scope._sendMessage = function (type) {

            if (type === 'mail') {
                $scope._newMsg.SendMessageAndMail = true;
                if ($scope._newMsg.ToPartnerEmail.length < 1) {
                    alert('Please choose a recipient.');
                    return;
                }
            }
            $scope._newMsg.OrganizationId = _orgId;

            var commonBlock = blockUI.instances.get('commonBlockUI');

            //handle file attach
            var msgFileModel = $scope.msgFiles && $scope.msgFiles.length ? $scope.msgFiles : "";

                $scope.msgFileUpload[0] = $upload.upload({
                    url: apiURL + "/Message/SendMessageV2",
                    method: "POST",
                    data: { message: $scope._newMsg },
                    file: msgFileModel
                }).success(function (data, status) {
                    commonBlock.stop();
                    var config = {
                        ShowLoader: true,
                        LoaderText: "Updating..",
                        ShowSuccessMessage: true,
                        ShowErrorMessage: true,
                        DefaultSuccessMessage: "Message sent successfully."
                    }
                    global.apiSuccessHandler(data, status, "post", inform, config, "");

                    initMsgFile();
                    $scope._newMsg = {
                        ToPartnerEmail: $scope.selectedPartnerEmail,
                        MessageState: 'N',
                        ParentId: '',
                        PrivateMessageGuid: ''
                    };

                }).error(function (data, status) {
                    commonBlock.stop();
                    global.apiErrorHandler(data, status, inform);

                });
            
        };

        // attach file in msg compose
        var initMsgFile = function () {
            $scope.msgFileUpload = [];
            $scope.msgFiles = [];
        }
        initMsgFile();


        $scope.onMsgFileSelect = function ($files) {
            if ($files) {
                for (var i = 0; i < $files.length; i++) {
                    $scope.msgFiles.push($files[i]);
                }

            }
        }
        $scope.abortMsgFileUpload = function (index) {
            $scope.msgFileUpload[index].abort();
        }
        $scope.removeMsgFile = function (idx) {
            $scope.msgFiles.splice(idx, 1);
        }

    }]);
})(angular.module('PartnerModule', []));