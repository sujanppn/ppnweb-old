(function (module) {
    module.controller('SurveyFormViewerCtrl', ['$scope', '$compile', 'API', 'localStorageService', '$controller', function ($scope, $compile, API, localStorageService, $controller) {

        var isMobNTab = window.global.isTabOrMobile;

        if (isMobNTab) {
            $scope.isMobNTab = true;
        }
        else {
            $scope.isMobNTab = false;
        }

        $scope._eventMetaId = "";
        $scope._surveyId = "";

        var _orgId = 0;
        if (localStorage._OrgId && localStorage._OrgId !== '0') {
            _orgId = parseInt(localStorage._OrgId);
        }

        // if parent 
        $scope._userType = "";
        if (localStorage._UserType) {
            $scope._userType = localStorage._UserType;
        }
        var _selectedChildUserId = 0;
        var _isParent = false;
        if ($scope._userType === "Parent") {
            _isParent = true;
            _selectedChildUserId = localStorageService.getSelectdChildUserId();
        }

        var params = {};
        var vm = this;
        vm.imageType = '';
        vm.imageType = 'F';
        vm.bodyparts = [];
        vm.isCloseBodyPart = 0;
        $scope.options = {
            format: "0.0",
            decimals: 1
        };
        vm.showOnlyPlayer = (localStorage._UserType == "Player" || localStorage._UserType == "Parent") ? true : false;

        vm.form = {
            model: {},
            submit: function () {
                if (localStorage._UserType == 'Coach' && vm.form.dataSource.UserSurveyId <= 0) {
                    alert("Please select a player first");
                    return;
                }
                var m = vm.form.model;

                var ansId = 0, ansTxt = '', qtnId = 0, bp = [];
                var ansModel = [];
                var length = vm.questions.length;
                for (var i = 0; i < length; i++) { // qtn loop

                    qtnId = vm.questions[i].QuestionId;


                    if (vm.questions[i].QuestionTypeLookUpName === 'checkbox') {

                        angular.forEach(vm.questions[i].QuestionOption, function (item, key) {
                            bp = [];
                            angular.forEach(m['bodypartsimg' + qtnId], function (itemb, $index) {
                                bp.push({
                                    BodypartId: itemb.BodyPartId,
                                    BodyPainTypeId: itemb.BodyPainTypeId,
                                    Severity: itemb.Severity
                                });
                            });
                            if (item.IsChecked === true) {
                                ansModel.push({
                                    QuestionId: qtnId,
                                    AnsOptionId: item.QuestionOptionId,
                                    AnsText: m['anstxt' + qtnId] ? m['anstxt' + qtnId].toString() : '',
                                    BodypartIds: bp
                                });
                            }
                        });


                        //angular.forEach(vm.questions[i].QuestionOption, function (item, key) {
                        //    if (m['ans' + item.QuestionOptionId]) {
                        //        bp = [];
                        //        angular.forEach(m['bodypartsimg' + qtnId], function (item, $index) {
                        //            bp.push({
                        //                BodypartId: item.BodyPartId,
                        //                BodyPainTypeId: item.BodyPainTypeId,
                        //                Severity: item.Severity
                        //            });
                        //        });
                        //        ansModel.push({
                        //            QuestionId: qtnId,
                        //            AnsOptionId: item.QuestionOptionId,
                        //            AnsText: m['anstxt' + qtnId] ? m['anstxt' + qtnId].toString() : '',
                        //            BodypartIds: bp
                        //        });
                        //    }
                        //});

                    } else {
                        if (m['ans' + qtnId] || m['anstxt' + qtnId]) {
                            bp = [];
                            angular.forEach(m['bodypartsimg' + qtnId], function (item, $index) {
                                bp.push({
                                    BodypartId: item.BodyPartId,
                                    BodyPainTypeId: item.BodyPainTypeId,
                                    Severity: item.Severity
                                });
                            });
                            ansModel.push({
                                QuestionId: qtnId,
                                AnsOptionId: m['ans' + qtnId] ? parseInt(m['ans' + qtnId]) : 0,
                                AnsText: m['anstxt' + qtnId] ? m['anstxt' + qtnId].toString() : '',
                                //BodypartIds: m['bodyparts' + qtnId] ? m['bodyparts' + qtnId] : []
                                BodypartIds: bp
                            });
                        }
                    }
                }

                var saveObj = {
                    SurveyUserId: vm.form.dataSource.UserSurveyId,
                    SurveyId: params.SurveyId,
                    EventMetaId: params.EventMetaId,
                    IsSubmitted: true,
                    SurveyAnswers: ansModel
                };

                if (_isParent) {
                    saveObj.UserId = _selectedChildUserId;
                }

                API.post('/Survey/SurveyAnswersSubmit', JSON.stringify(saveObj)).then(function (data) {
                    if (params.IsSurveySkipped) {
                        var model = {};
                        model.SkipFlag = false;
                        model.EventMetaId = params.EventMetaId;
                        API.post('/Survey/UserSurveySkipUpdate', model, { ShowLoader: true, }).then(function (data) {
                        }, function (res) {
                        });
                    }
                    setTimeout(function () {
                        global.slideModalShow('#surveyFormSlider', '.page-header', 'S', { "z-index": "10005" });
                        vm.questions = [];
                        surveyForm = {};
                        alert('Thank you! You have succesfully completed a survey.');
                        if (callBackFunctionParent) {
                            callBackFunctionParent();
                        }

                        if (localStorage._UserType == 'Coach') {
                            _selectedPlayerUserId = "";
                            $scope.selectedPlayerName = "";

                            //To reload newly added added player in survey list
                            $controller('SurveyReportSliderCtrl', { $scope: $scope.getUserListOfSurvey(saveObj.EventMetaId, saveObj.SurveyId) });

                        }
                    }, 1000);
                });
            },
            dataSource: {}
        };
        $scope.isReadOnly = false;
        $scope._surveyName = '';
        $scope._surveyInstruction = '';

        $scope._selectedQtnIdForBodyParts = 0;
        $scope.bodyPainType = [];
        $scope.bodyPainTypeIdVal = '';

        var getSurveyForm = function (eventMetaId, surveyId) {

            var surveyUrl = "";
            if (localStorage._UserType == 'Coach') {
                surveyUrl = eventMetaId ? ('/Survey/GetUserSurveyQuestionV2/' + eventMetaId + '/' + surveyId + '/' + _selectedPlayerUserId) : ('/Survey/GetSurveyQuestion/' + surveyId);
            }
            else {
                surveyUrl = eventMetaId ? ('/Survey/GetUserSurveyQuestionV2/' + eventMetaId + '/' + surveyId) : ('/Survey/GetSurveyQuestion/' + surveyId);
                if (_isParent) {
                    surveyUrl = eventMetaId ? ('/Survey/GetUserSurveyQuestionV2/' + eventMetaId + '/' + surveyId + '/' + _selectedChildUserId) : ('/Survey/GetSurveyQuestion/' + surveyId);
                }
            }

            API.get(surveyUrl).then(function (data) {
                if (data && data.Data) {
                    vm.form.dataSource = data.Data;
                    //vm.form.model = {};
                    try {
                        if (eventMetaId) {
                            vm.questions = data.Data.SurveyQuestionJson.SurveyPages[0].SurveyQuestion;
                            $scope._surveyName = data.Data.SurveyQuestionJson.SurveyName;
                            $scope.surveyInstruction = data.Data.SurveyQuestionJson.SurveyInstruction;

                        }
                        else {
                            vm.questions = data.Data.SurveyPages[0].SurveyQuestion;
                            $scope._surveyName = data.Data.SurveyName;
                            $scope.surveyInstruction = data.Data.SurveyInstruction;

                        }
                        renderSurveyAnswer();
                    } catch (e) {
                        console.log(e);
                    }
                    //formGenerator();
                }

            });
        };
        var callBackFunctionParent = null;
        var getBodyPartList = function (EventMetaId, SurveyId) {
            API.get('/ActivityBuilder/GetBodyParts', { ShowLoader: true }).then(function (data) {
                if (data) {
                    vm.bodyparts = data;
                    getSurveyForm(EventMetaId, SurveyId);
                    global.slideModalShow('#surveyFormSlider', '.page-header', 'S', { 'z-index': '100005' });
                }
            });
        };

        var renderSurveyAnswer = function () {
            vm.form.model = {};
            var m = vm.form.model;
            var length = vm.questions.length;
            var bodyPartArray = [];

            //for (var i = 0; i < length; i++) {
            //    if (vm.questions[i].UserSurveyAns) {
            //        vm.form.model['ans' + vm.questions[i].QuestionId] = vm.questions[i].UserSurveyAns.AnsOptionId;
            //        vm.form.model['anstxt' + vm.questions[i].QuestionId] = vm.questions[i].UserSurveyAns.AnsText;
            //        //   vm.form.model['bodyparts' + vm.questions[i].QuestionId] = vm.questions[i].UserSurveyAns.Bodyparts;
            //        bodyPartArray = [];

            //        bodyPartArray = vm.questions[i].UserSurveyAns.Bodyparts;
            //        vm.form.model['bodypartsimg' + vm.questions[i].QuestionId] = [];
            //        if (bodyPartArray && bodyPartArray.length > 0) {

            //            angular.forEach(bodyPartArray, function (item, $index) {

            //                vm.form.model['bodypartsimg' + vm.questions[i].QuestionId].push({
            //                    //Name: 'Chest',
            //                    //BodyPartId: item.BodypartId,
            //                    //BodyPainTypeName: global.getMatchedPropertyByProperty($scope.bodyPainType, 'Id', item.BodyPainTypeId, 'Value'),
            //                    //BodyPainTypeId: item.BodyPainTypeId,
            //                    //Severity: item.Severity,

            //                    Name: item.BodyPartsLookup,
            //                    BodyPartId: item.BodypartsId,
            //                    DisplayName: global.getMatchedPropertyByProperty(vm.bodyparts, 'LookupName', item.BodyPartsLookup, 'Value'),
            //                    BodyPainTypeName: item.BodyPainTypeLookup,
            //                    BodyPainTypeId: item.BodyPainTypeId,
            //                    Severity: item.Severity
            //                });

            //            });

            //        }

            //    }
            //}




            for (var i = 0; i < length; i++) {

                if (vm.questions[i].UserSurveyAns.length > 0) {

                    if (vm.questions[i].UserSurveyAns.length === 1 && vm.questions[i].QuestionTypeLookUpName !== "checkbox") {
                        vm.form.model['ans' + vm.questions[i].QuestionId] = vm.questions[i].UserSurveyAns[0].AnsOptionId;
                        vm.form.model['anstxt' + vm.questions[i].QuestionId] = vm.questions[i].UserSurveyAns[0].AnsText;
                    }

                    if (vm.questions[i].QuestionTypeLookUpName === "checkbox") {
                        angular.forEach(vm.questions[i].UserSurveyAns, function (itemA, keyA) {
                            var indx = global.getMatchedIndexByObject(vm.questions[i].QuestionOption, 'QuestionOptionId', itemA.AnsOptionId);
                            if (indx >= 0) {
                                vm.questions[i].QuestionOption[indx].IsChecked = true;
                            } else {
                                vm.questions[i].QuestionOption[indx].IsChecked = false;
                            }
                        });

                        //angular.forEach(vm.questions[i].UserSurveyAns, function (item, key) {
                        //    console.log(item.AnsOptionId);
                        //    vm.form.model['ans' + item.AnsOptionId] = true;
                        //    console.log(vm.form.model['ans' + item.AnsOptionId]);
                        //});
                    }

                    bodyPartArray = [];
                    if (vm.questions[i].UserSurveyAns.length === 1) {
                        bodyPartArray = vm.questions[i].UserSurveyAns[0].Bodyparts;
                    }
                    vm.form.model['bodypartsimg' + vm.questions[i].QuestionId] = [];
                    if (bodyPartArray && bodyPartArray.length > 0) {
                        angular.forEach(bodyPartArray, function (item, $index) {
                            vm.form.model['bodypartsimg' + vm.questions[i].QuestionId].push({
                                Name: item.BodyPartsLookup,
                                BodyPartId: item.BodypartsId,
                                DisplayName: global.getMatchedPropertyByProperty(vm.bodyparts, 'LookupName', item.BodyPartsLookup, 'Value'),
                                BodyPainTypeName: item.BodyPainTypeLookup,
                                BodyPainTypeId: item.BodyPainTypeId,
                                Severity: item.Severity
                            });
                        });
                    }
                }
            }
            //console.log(vm.form.model);
            formGenerator();
        };

        $scope.$on('OpenSurveyForm', function (event, data, callBackFunction) {
            callBackFunctionParent = callBackFunction;
            $scope._eventMetaId = data.EventMetaId;
            $scope._surveyId = data.SurveyId;
            params = {};
            if (data.SurveyId) {
                params = data;
                if (data.IsReadOnly) {
                    $scope.isReadOnly = data.IsReadOnly;
                }
                $('#radOnlyEvent').modal('hide');
                getBodyPartList(data.EventMetaId, data.SurveyId);
            }
        });

        var _skipSurvey = function (eventMetaId) {
            if (confirm("Are you sure you want to skip survey?")) {
                var model = {};
                model.SkipFlag = true;
                model.EventMetaId = eventMetaId;
                if (_isParent) {
                    model.UserId = _selectedChildUserId;
                }
                API.post('/Survey/UserSurveySkipUpdate', model, { ShowLoader: true }).then(function (data) {
                    if (callBackFunctionParent) {
                        callBackFunctionParent();
                    }
                    vm.surveyFormSliderCloseBtn();
                }, function (res) {
                    console.log('error');
                    console.log(res);
                });
            }
        };

        vm._skipSurvey = function () {
            _skipSurvey(params.EventMetaId);
        };

        // Logic to generate form elements on the basis of JSON data
        //var formGenerator = function () {
        //    var canWriteOptionList = [], bodyPartOptionList = [];
        //    var tempTextHtml = '', bodyPartHtml = '';
        //    var length = vm.questions.length;

        //    var optionLength = 0, min = '', max = '', elementType = '';
        //    var formHtml = '';
        //    for (var i = 0; i < length; i++) {
        //        tempTextHtml = '';
        //        bodyPartHtml = '';
        //        elementType = vm.questions[i].QuestionTypeLookUpName;

        //        console.log(vm.questions[i].Question);

        //        formHtml += '<label>' + vm.questions[i].Question + '</label>';
        //        console.log(elementType);
        //        if (elementType === 'number') {

        //            formHtml += '<div style="position: relative; width: 100%; overflow: visible; margin: 0px auto">';
        //            formHtml += '<input kendo-slider ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '" k-tooltip="{ enabled: true }"  k-large-step="1" style="width: 400px;"';

        //            // Fill the value
        //            if (vm.questions[i].UserSurveyAns && vm.questions[i].UserSurveyAns.AnsText) {
        //                formHtml += 'value="' + vm.questions[i].UserSurveyAns.AnsText + '"';
        //            }

        //            if (vm.questions[i].QuestionOption && vm.questions[i].QuestionOption.length) {
        //                min = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 1, 'OptionText');
        //                max = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 2, 'OptionText');

        //                if (min) {
        //                    formHtml += ' k-min="' + min + '"';
        //                }
        //                if (max) {
        //                    formHtml += ' k-max="' + max + '"';
        //                }
        //            }
        //            formHtml += '/>';
        //            formHtml += '</div>';
        //        }
        //        else if (elementType === 'longtext') {
        //            formHtml += '<textarea rows="3" cols="40" class="form-control"  ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '"></textarea>';
        //        }
        //        else if (elementType === 'text' || elementType === 'shorttext') {
        //            formHtml += '<input class="form-control" type="text" ng-trim="false" maxlength="{{90}}" ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '">';
        //        }
        //        else if (elementType === 'radio') {

        //            bodyPartOptionList = global.getMatchedListByProperty(vm.questions[i].QuestionOption, 'HasBodyParts', 1);

        //            if (bodyPartOptionList && bodyPartOptionList.length) {
        //                bodyPartHtml = '<div ng-if="';

        //                for (var m = 0; m < bodyPartOptionList.length; m++) {
        //                    if (m > 0) {
        //                        bodyPartHtml += ' || ';
        //                    }
        //                    bodyPartHtml += 'vm.form.model.ans' + vm.questions[i].QuestionId + '==' + bodyPartOptionList[m].QuestionOptionId;
        //                }
        //                bodyPartHtml += '">';
        //                bodyPartHtml += '<span style="display:none;"><select kendo-multi-select="bp' + vm.questions[i].QuestionId + '" k-data-source="vm.bodyparts" k-data-text-field="\'Value\'"' +
        //                    ' k-data-value-field="\'Id\'" k-auto-close="false" k-placeholder="\'Select body parts..\'"';
        //                bodyPartHtml += 'ng-model="vm.form.model.bodyparts' + vm.questions[i].QuestionId + '" style="width: 400px !important;float: left;margin: 10px 0;">';
        //                bodyPartHtml += '</select> </span> <span class="hover-link" ng-click="vm.openBodyPartsSlider(' + vm.questions[i].QuestionId + ')" style="position: relative;left: 15px;margin-top:8px;display:inline-block;">' +
        //                    '<span>Select</span></span><br><div style="margin-left: 15px;" class="clearfix" ng-show="vm.form.model.bodypartsimg' + vm.questions[i].QuestionId +
        //                    '">' +
        //                    '<div class="table-responsive"><table class="table table-striped table-bordered" ng-if="vm.form.model.bodypartsimg' + vm.questions[i].QuestionId + '.length>0">' +
        //                    '<thead><th>Body Part</th><th>Pain Type</th><th>Severity</th></thead>' +
        //                    '<tbody><tr ng-repeat="b in vm.form.model.bodypartsimg' + vm.questions[i].QuestionId + ' track by $index">' +
        //                    '<td> {{b.DisplayName}}  </td>' +
        //                    '<td> {{b.BodyPainTypeName}}  </td>' +
        //                    '<td> {{b.Severity}}  </td>' +
        //                    '</tr>' +
        //                    '</tbody></table></div>' +
        //                    '' + '' +
        //                    '</div></div>';

        //                bodyPartHtml += '</div>';
        //            }
        //            canWriteOptionList = global.getMatchedListByProperty(vm.questions[i].QuestionOption, 'CanWrite', 1);
        //            if (canWriteOptionList && canWriteOptionList.length) {
        //                tempTextHtml = '<div> <div ng-if="';
        //                for (var k = 0; k < canWriteOptionList.length; k++) {
        //                    if (k > 0) {
        //                        tempTextHtml += ' || ';
        //                    }
        //                    tempTextHtml += 'vm.form.model.ans' + vm.questions[i].QuestionId + '==' + canWriteOptionList[k].QuestionOptionId;
        //                }
        //                tempTextHtml += '">';
        //                tempTextHtml += '<input class="form-control" type="text" ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '" placeholder="Please write a note">';
        //                tempTextHtml += "</div></div>";
        //            }
        //            formHtml += '<div class="fs-13" style="margin-left: 10px;">';
        //            optionLength = vm.questions[i].QuestionOption.length;

        //            for (var j = 0; j < optionLength; j++) {
        //                formHtml += '<input id="opt' + vm.questions[i].QuestionOption[j].QuestionOptionId + '" name="opt' + vm.questions[i].QuestionOption[j].QuestionOptionId + '" type="radio" ng-model="vm.form.model.ans' + vm.questions[i].QuestionId +
        //                    '" value="' + vm.questions[i].QuestionOption[j].QuestionOptionId + '" ng-click="getOptVal(' + vm.questions[i].QuestionOption[j].HasBodyParts + ',' + vm.questions[i].QuestionId + ',' + vm.questions[i].QuestionOption[j].QuestionOptionId + ')"><span style="margin: 0 15px 0 5px;font-size:12px;" for="opt' +
        //                    vm.questions[i].QuestionOption[j].QuestionOptionId + '">' + vm.questions[i].QuestionOption[j].OptionText + '</span>';
        //            }
        //            formHtml += '</div>';
        //            formHtml += bodyPartHtml;
        //            formHtml += tempTextHtml;
        //        }
        //        else if (elementType === 'select') {
        //            formHtml += '<select class="form-control" ng-model="vm.form.model.ans' + vm.questions[i].QuestionId + '" ng-options="m.QuestionOptionId as m.OptionText for m in vm.questions[' + i + '].QuestionOption">';
        //            formHtml += '<option value="">Select..</option>';
        //            formHtml += '</select>';
        //        }
        //        else if (elementType === 'multiselect') {
        //            formHtml += '<select kendo-multi-select="multi' + vm.questions[i].QuestionId + '" k-data-source="vm.questions[' + i + '].QuestionOption" ng-model="vm.form.model.ans' +
        //                vm.questions[i].QuestionId + '" k-data-text-field="\'OptionText\'" k-data-value-field="\'QuestionOptionId\'" k-auto-close="false"></select>';
        //            formHtml += '</select>';
        //        }
        //        else if (elementType === 'checkbox') {
        //            var html = "";
        //            angular.forEach(vm.questions[i].QuestionOption, function (item, key) {
        //                item.IsChecked = false;
        //            });
        //            bodyPartOptionList = global.getMatchedListByProperty(vm.questions[i].QuestionOption, 'HasBodyParts', 1);
        //            if (bodyPartOptionList && bodyPartOptionList.length) {
        //                bodyPartHtml = '<div ng-if="';
        //                for (var m = 0; m < bodyPartOptionList.length; m++) {
        //                    if (m > 0) {
        //                        bodyPartHtml += ' || ';
        //                    }
        //                    bodyPartHtml += 'vm.form.model.ans' + vm.questions[i].QuestionId + '==' + bodyPartOptionList[m].QuestionOptionId;
        //                }
        //                bodyPartHtml += '">';
        //                bodyPartHtml += '<span style="display:none;"><select kendo-multi-select="bp' + vm.questions[i].QuestionId + '" k-data-source="vm.bodyparts" k-data-text-field="\'Value\'"' +
        //                    ' k-data-value-field="\'Id\'" k-auto-close="false" k-placeholder="\'Select body parts..\'"';
        //                bodyPartHtml += 'ng-model="vm.form.model.bodyparts' + vm.questions[i].QuestionId + '" style="width: 400px !important;float: left;margin: 10px 0;">';
        //                bodyPartHtml += '</select> </span> <span class="hover-link" ng-click="vm.openBodyPartsSlider(' + vm.questions[i].QuestionId + ')" style="position: relative;left: 15px;margin-top:8px;display:inline-block;">' +
        //                    '<span>Select</span></span><br><div style="margin-left: 15px;" class="clearfix" ng-show="vm.form.model.bodypartsimg' + vm.questions[i].QuestionId +
        //                    '">' +
        //                    '<div class="table-responsive"><table class="table table-striped table-bordered" ng-if="vm.form.model.bodypartsimg' + vm.questions[i].QuestionId + '.length>0">' +
        //                    '<thead><th>Body Part</th><th>Pain Type</th><th>Severity</th></thead>' +
        //                    '<tbody><tr ng-repeat="b in vm.form.model.bodypartsimg' + vm.questions[i].QuestionId + ' track by $index">' +
        //                    '<td> {{b.DisplayName}}  </td>' +
        //                    '<td> {{b.BodyPainTypeName}}  </td>' +
        //                    '<td> {{b.Severity}}  </td>' +
        //                    '</tr>' +
        //                    '</tbody></table></div>' +
        //                    '' + '' +
        //                    '</div></div>';
        //                bodyPartHtml += '</div>';
        //            }
        //            canWriteOptionList = global.getMatchedListByProperty(vm.questions[i].QuestionOption, 'CanWrite', 1);
        //            if (canWriteOptionList && canWriteOptionList.length) {
        //                tempTextHtml = '<div> <div ng-if="';
        //                for (var k = 0; k < canWriteOptionList.length; k++) {
        //                    if (k > 0) {
        //                        tempTextHtml += ' || ';
        //                    }
        //                    tempTextHtml += 'vm.form.model.ans' + vm.questions[i].QuestionId + '==' + canWriteOptionList[k].QuestionOptionId;
        //                }
        //                tempTextHtml += '">';
        //                tempTextHtml += '<input class="form-control" type="text" ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '" placeholder="Please write a note">';
        //                tempTextHtml += "</div></div>";
        //            }
        //            formHtml += '<div class="fs-13" style="margin-left: 10px;">';
        //            optionLength = vm.questions[i].QuestionOption.length;
        //            for (var j = 0; j < optionLength; j++) {
        //                formHtml += '<input type="checkbox" ng-model="vm.form.model.ans' + vm.questions[i].QuestionOption[j].QuestionOptionId + '">' + vm.questions[i].QuestionOption[j].OptionText + '</br>';
        //            }
        //            formHtml += '</div>';
        //            formHtml += bodyPartHtml;
        //            formHtml += tempTextHtml;
        //            formHtml += tempTextHtml;
        //        }
        //    }
        //    $("#survey").html("").append(formHtml);
        //    $compile($("#survey").contents())($scope);
        //};



        var formGenerator = function () {
            var canWriteOptionList = [], bodyPartOptionList = [];
            var tempTextHtml = '', bodyPartHtml = '';
            var length = vm.questions.length;

            var optionLength = 0, min = '', max = '', elementType = '';
            var formHtml = '';
            for (var i = 0; i < length; i++) {
                tempTextHtml = '';
                bodyPartHtml = '';
                elementType = vm.questions[i].QuestionTypeLookUpName;
                formHtml += '<label>' + vm.questions[i].Question + '</label>';
                if (elementType === 'number') {
                    formHtml += '<div style="position: relative; width: 100%; overflow: visible; margin: 0px auto">';

                    if (vm.questions[i].QuestionOption && vm.questions[i].QuestionOption.length) {
                        var maxValueRange = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 2, 'OptionText');
                        maxValueRange = parseInt(maxValueRange);
                        if (maxValueRange && maxValueRange <= 10) {
                            formHtml += '<input kendo-slider ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '" k-tooltip="{ enabled: true }"  k-large-step="1" style="width: 400px;"';
                            // Fill the value
                            if (vm.questions[i].UserSurveyAns.length === 1) {
                                if (vm.questions[i].UserSurveyAns.length && vm.questions[i].UserSurveyAns[0].AnsText) {
                                    formHtml += 'value="' + vm.questions[i].UserSurveyAns[0].AnsText + '"';
                                }
                            }
                            if (vm.questions[i].QuestionOption && vm.questions[i].QuestionOption.length) {
                                min = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 1, 'OptionText');
                                max = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 2, 'OptionText');
                                if (min) {
                                    formHtml += ' k-min="' + parseInt(min) + '"';
                                }
                                if (max) {
                                    formHtml += ' k-max="' + parseInt(max) + '"';
                                }
                            }
                            formHtml += '/>';
                        } else {
                            min = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 1, 'OptionText');
                            max = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 2, 'OptionText');
                            formHtml += '<div>' + '<p style="display:none;"></p>';
                            formHtml += '<div class="range-slider">';
                            formHtml += '<input class="range-slider__range" ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '" type="range" value="' + 0 + '" min="' + min + '" max="' + max + '">';
                            formHtml += '<span class="range-slider__value" ng-if="vm.form.model.anstxt' + vm.questions[i].QuestionId + '>0">{{vm.form.model.anstxt' + vm.questions[i].QuestionId + '}}</span>';
                            formHtml += '</div>';
                            vm.form.model['anstxt' + vm.questions[i].QuestionId] = (vm.questions[i].UserSurveyAns.length === 1) ? parseInt(vm.questions[i].UserSurveyAns[0].AnsText) : 0;
                            formHtml += '</div>';
                        }
                    } else {
                        formHtml += '<input kendo-slider ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '" k-tooltip="{ enabled: true }"  k-large-step="1" style="width: 400px;"';
                        // Fill the value
                        if (vm.questions[i].UserSurveyAns.length === 1) {
                            if (vm.questions[i].UserSurveyAns.length && vm.questions[i].UserSurveyAns[0].AnsText) {
                                formHtml += 'value="' + vm.questions[i].UserSurveyAns[0].AnsText + '"';
                            }
                        }
                        if (vm.questions[i].QuestionOption && vm.questions[i].QuestionOption.length) {
                            min = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 1, 'OptionText');
                            max = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 2, 'OptionText');
                            if (min) {
                                formHtml += 'k-min="' + 0 + '"';
                            }
                            if (max) {
                                formHtml += 'k-max="' + 10 + '"';
                            }
                        }
                        formHtml += '/>';
                    }

                    //formHtml += '<input kendo-slider ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '" k-tooltip="{ enabled: true }"  k-large-step="1" style="width: 400px;"';
                    //// Fill the value
                    //if (vm.questions[i].UserSurveyAns.length === 1) {
                    //    if (vm.questions[i].UserSurveyAns.length && vm.questions[i].UserSurveyAns[0].AnsText) {
                    //        formHtml += 'value="' + vm.questions[i].UserSurveyAns[0].AnsText + '"';
                    //    }
                    //}
                    //if (vm.questions[i].QuestionOption && vm.questions[i].QuestionOption.length) {
                    //    min = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 1, 'OptionText');
                    //    max = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 2, 'OptionText');
                    //    if (min) {
                    //        formHtml += ' k-min="' + parseInt(min) + '"';
                    //    }
                    //    if (max) {
                    //        formHtml += ' k-max="' + parseInt(max) + '"';
                    //    }
                    //} else {
                    //    formHtml += ' k-min="' + 0 + '"';
                    //    formHtml += ' k-max="' + 10 + '"';
                    //}
                    //formHtml += '/>';

                    formHtml += '</div>';
                }
                else if (elementType === 'decimal') {
                    formHtml += '<div style="position: relative; width: 100%; overflow: visible; margin: 0px auto">';

                    //<input id="currency" name="currency" kendo-numeric-text-box k-options="options" k-ng-model="val" k-value="30" k-min="1" k-max="99.9" />
                    formHtml += '<input kendo-numeric-text-box k-options="options" k-ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '"style=""';

                    // Fill the value
                    if (vm.questions[i].UserSurveyAns.length === 1) {
                        if (vm.questions[i].UserSurveyAns.length && vm.questions[i].UserSurveyAns[0].AnsText) {
                            formHtml += 'k-value="' + vm.questions[i].UserSurveyAns[0].AnsText + '"';
                        }
                    }


                    formHtml += ' k-min="' + 1 + '"';
                    formHtml += ' k-max="' + 99.9 + '"';


                    //if (vm.questions[i].QuestionOption && vm.questions[i].QuestionOption.length) {
                    //    min = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 1, 'OptionText');
                    //    max = global.getMatchedPropertyByProperty(vm.questions[i].QuestionOption, 'DisplayOrder', 2, 'OptionText');

                    //    if (min) {
                    //        formHtml += ' k-min="' + 1 + '"';
                    //    }
                    //    if (max) {
                    //        formHtml += ' k-max="' + 99.9 + '"';
                    //    }
                    //}
                    formHtml += '/>';
                    formHtml += '</div>';
                }
                else if (elementType === 'longtext') {
                    formHtml += '<textarea rows="3" cols="40" class="form-control"  ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '"></textarea>';
                }
                else if (elementType === 'text' || elementType === 'shorttext') {
                    formHtml += '<input class="form-control" type="text" ng-trim="false" maxlength="{{90}}" ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '">';
                }
                else if (elementType === 'radio') {

                    bodyPartOptionList = global.getMatchedListByProperty(vm.questions[i].QuestionOption, 'HasBodyParts', 1);

                    if (bodyPartOptionList && bodyPartOptionList.length) {
                        bodyPartHtml = '<div ng-if="';

                        for (var m = 0; m < bodyPartOptionList.length; m++) {
                            if (m > 0) {
                                bodyPartHtml += ' || ';
                            }
                            bodyPartHtml += 'vm.form.model.ans' + vm.questions[i].QuestionId + '==' + bodyPartOptionList[m].QuestionOptionId;
                        }
                        bodyPartHtml += '">';
                        bodyPartHtml += '<span style="display:none;"><select kendo-multi-select="bp' + vm.questions[i].QuestionId + '" k-data-source="vm.bodyparts" k-data-text-field="\'Value\'"' +
                            ' k-data-value-field="\'Id\'" k-auto-close="false" k-placeholder="\'Select body parts..\'"';
                        bodyPartHtml += 'ng-model="vm.form.model.bodyparts' + vm.questions[i].QuestionId + '" style="width: 400px !important;float: left;margin: 10px 0;">';
                        bodyPartHtml += '</select> </span> <span class="hover-link" ng-click="vm.openBodyPartsSlider(' + vm.questions[i].QuestionId + ')" style="position: relative;left: 15px;margin-top:8px;display:inline-block;">' +
                            '<span>Select</span></span><br><div style="margin-left: 15px;" class="clearfix" ng-show="vm.form.model.bodypartsimg' + vm.questions[i].QuestionId +
                            '">' +
                            '<div class="table-responsive"><table class="table table-striped table-bordered" ng-if="vm.form.model.bodypartsimg' + vm.questions[i].QuestionId + '.length>0">' +
                            '<thead><th>Body Part</th><th>Pain Type</th><th>Severity</th></thead>' +
                            '<tbody><tr ng-repeat="b in vm.form.model.bodypartsimg' + vm.questions[i].QuestionId + ' track by $index">' +
                            '<td> {{b.DisplayName}}  </td>' +
                            '<td> {{b.BodyPainTypeName}}  </td>' +
                            '<td> {{b.Severity}}  </td>' +
                            '</tr>' +
                            '</tbody></table></div>' +
                            '' + '' +
                            '</div></div>';

                        bodyPartHtml += '</div>';
                    }
                    canWriteOptionList = global.getMatchedListByProperty(vm.questions[i].QuestionOption, 'CanWrite', 1);
                    if (canWriteOptionList && canWriteOptionList.length) {
                        tempTextHtml = '<div> <div ng-if="';
                        for (var k = 0; k < canWriteOptionList.length; k++) {
                            if (k > 0) {
                                tempTextHtml += ' || ';
                            }
                            tempTextHtml += 'vm.form.model.ans' + vm.questions[i].QuestionId + '==' + canWriteOptionList[k].QuestionOptionId;
                        }
                        tempTextHtml += '">';
                        tempTextHtml += '<input class="form-control" type="text" ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '" placeholder="Please write a note">';
                        tempTextHtml += "</div></div>";
                    }
                    formHtml += '<div class="fs-13" style="margin-left: 10px;">';
                    optionLength = vm.questions[i].QuestionOption.length;

                    for (var j = 0; j < optionLength; j++) {
                        formHtml += '<input id="opt' + vm.questions[i].QuestionOption[j].QuestionOptionId + '" name="opt' + vm.questions[i].QuestionOption[j].QuestionOptionId + '" type="radio" ng-model="vm.form.model.ans' + vm.questions[i].QuestionId +
                            '" value="' + vm.questions[i].QuestionOption[j].QuestionOptionId + '" ng-click="getOptVal(' + vm.questions[i].QuestionOption[j].HasBodyParts + ',' + vm.questions[i].QuestionId + ',' + vm.questions[i].QuestionOption[j].QuestionOptionId + ')"><span style="margin: 0 15px 0 5px;font-size:12px;" for="opt' +
                            vm.questions[i].QuestionOption[j].QuestionOptionId + '">' + vm.questions[i].QuestionOption[j].OptionText + '</span>';
                    }
                    formHtml += '</div>';
                    formHtml += bodyPartHtml;
                    formHtml += tempTextHtml;
                }
                else if (elementType === 'select') {
                    formHtml += '<select class="form-control" ng-model="vm.form.model.ans' + vm.questions[i].QuestionId + '" ng-options="m.QuestionOptionId as m.OptionText for m in vm.questions[' + i + '].QuestionOption">';
                    formHtml += '<option value="">Select..</option>';
                    formHtml += '</select>';
                }
                else if (elementType === 'multiselect') {
                    formHtml += '<select kendo-multi-select="multi' + vm.questions[i].QuestionId + '" k-data-source="vm.questions[' + i + '].QuestionOption" ng-model="vm.form.model.ans' +
                        vm.questions[i].QuestionId + '" k-data-text-field="\'OptionText\'" k-data-value-field="\'QuestionOptionId\'" k-auto-close="false"></select>';
                    formHtml += '</select>';
                }
                else if (elementType === 'checkbox') {

                    bodyPartOptionList = global.getMatchedListByProperty(vm.questions[i].QuestionOption, 'HasBodyParts', 1);

                    if (bodyPartOptionList && bodyPartOptionList.length) {
                        bodyPartHtml = '<div ng-if="';

                        for (var m = 0; m < bodyPartOptionList.length; m++) {
                            if (m > 0) {
                                bodyPartHtml += ' || ';
                            }
                            bodyPartHtml += 'vm.form.model.ans' + vm.questions[i].QuestionId + '==' + bodyPartOptionList[m].QuestionOptionId;
                        }
                        bodyPartHtml += '">';
                        bodyPartHtml += '<span style="display:none;"><select kendo-multi-select="bp' + vm.questions[i].QuestionId + '" k-data-source="vm.bodyparts" k-data-text-field="\'Value\'"' +
                            ' k-data-value-field="\'Id\'" k-auto-close="false" k-placeholder="\'Select body parts..\'"';

                        bodyPartHtml += 'ng-model="vm.form.model.bodyparts' + vm.questions[i].QuestionId + '" style="width: 400px !important;float: left;margin: 10px 0;">';
                        bodyPartHtml += '</select> </span> <span class="hover-link" ng-click="vm.openBodyPartsSlider(' + vm.questions[i].QuestionId + ')" style="position: relative;left: 15px;margin-top:8px;display:inline-block;">' +
                            '<span>Select</span></span><br><div style="margin-left: 15px;" class="clearfix" ng-show="vm.form.model.bodypartsimg' + vm.questions[i].QuestionId +
                            '">' +
                            '<div class="table-responsive"><table class="table table-striped table-bordered" ng-if="vm.form.model.bodypartsimg' + vm.questions[i].QuestionId + '.length>0">' +
                            '<thead><th>Body Part</th><th>Pain Type</th><th>Severity</th></thead>' +
                            '<tbody><tr ng-repeat="b in vm.form.model.bodypartsimg' + vm.questions[i].QuestionId + ' track by $index">' +
                            '<td> {{b.DisplayName}}  </td>' +
                            '<td> {{b.BodyPainTypeName}}  </td>' +
                            '<td> {{b.Severity}}  </td>' +
                            '</tr>' +
                            '</tbody></table></div>' +
                            '' + '' +
                            '</div></div>';
                        bodyPartHtml += '</div>';
                    }

                    canWriteOptionList = global.getMatchedListByProperty(vm.questions[i].QuestionOption, 'CanWrite', 1);

                    if (canWriteOptionList && canWriteOptionList.length) {
                        tempTextHtml = '<div> <div ng-if="';
                        for (var k = 0; k < canWriteOptionList.length; k++) {
                            if (k > 0) {
                                tempTextHtml += ' || ';
                            }
                            tempTextHtml += 'vm.form.model.ans' + vm.questions[i].QuestionId + '==' + canWriteOptionList[k].QuestionOptionId;
                        }
                        tempTextHtml += '">';
                        tempTextHtml += '<input class="form-control" type="text" ng-model="vm.form.model.anstxt' + vm.questions[i].QuestionId + '" placeholder="Please write a note">';
                        tempTextHtml += "</div></div>";
                    }

                    formHtml += '<div class="fs-13" style="margin-left: 10px;">';
                    optionLength = vm.questions[i].QuestionOption.length;

                    //for (var j = 0; j < optionLength; j++) {
                    //    formHtml += '<input type="checkbox" ng-model="vm.form.model.ans' + vm.questions[i].QuestionOption[j].QuestionOptionId + '">' + vm.questions[i].QuestionOption[j].OptionText + '</br>';
                    //}

                    //formHtml += '<div class="table-responsive"><table class="table table-striped table-bordered">' +
                    //    '<tbody><tr ng-repeat="item in vm.questions[' + i + '].QuestionOption track by $index">' +
                    //    '<td> <input type="checkbox"  ng-model="item.IsChecked"/>{{item.OptionText}} </td>' +
                    //    '</tr>' +
                    //    '</tbody></table></div>';

                    formHtml += '<div class="row"><div  ng-repeat="item in vm.questions[' + i + '].QuestionOption track by $index" style="display:inline-block; margin:0px 25px 20px 0px;">' +
                        '<span style="vertical-align: middle; font-size: 12px;"> <input type="checkbox"  ng-model="item.IsChecked" style="margin-right:5px"/>{{item.OptionText}} </span>' +
                        '</div></div>';

                    formHtml += '</div>';
                    formHtml += bodyPartHtml;
                    formHtml += tempTextHtml;
                    formHtml += tempTextHtml;
                }
            }
            $("#survey").html("").append(formHtml);
            $compile($("#survey").contents())($scope);
        };



        vm.surveyFormSliderCloseBtn = function () {
            _selectedPlayerUserId = "";
            $scope.selectedPlayerName = "";
            global.slideModalShow('#surveyFormSlider', '.page-header', 'S', { "z-index": "10005" });
            $('#surveyFormSlider.popupSlide').removeAttr('size');
        };

        vm.surveyFormSliderCompExp = function () {
            global.slideModalMinMax('#surveyFormSlider', '.page-header', 'S', { "z-index": "10005" });
        };
        $scope.currentQuesBodyPart = 0;
        $scope.getOptVal = function (bodyPartVal, qId, val) {
            vm.imageType = '';
            vm.imageType = "F";
            $scope.currentQuesBodyPart = val;
            if (bodyPartVal == 1) {
                vm.openBodyPartsSlider(qId);
            }
        };

        vm.isCloseBodyPart = 0;
        vm.openBodyPartsSlider = function (questionId) {

            //vm.imageType = '';
            //vm.imageType = "F";

            $scope._selectedQtnIdForBodyParts = questionId;
            var img = $('.bp_img');
            $('area').mapster('set', false);

            var bp = vm.form.model['bodypartsimg' + questionId];

            if (bp && bp.length) {
                for (var i = 0; i < bp.length; i++) {

                    if (bp[i].BodyPainTypeName == 'pain' || bp[i].BodyPainTypeName == 'Pain') {

                        var redmodel = { "fillColor": "ff3420" };
                        img.mapster('set', true, bp[i].Name, redmodel);
                        // img.mapster('set', true, bp[i].Name, { 'fillColor': '0000ff' });
                    }

                    if (bp[i].BodyPainTypeName == 'soreness' || bp[i].BodyPainTypeName == 'Soreness') {

                        var yellomodel = { "fillColor": "ffff00" };
                        img.mapster('set', true, bp[i].Name, yellomodel);
                    }

                    if (bp[i].BodyPainTypeName == 'tightness' || bp[i].BodyPainTypeName == 'Tightness') {

                        var bluemodel = { "fillColor": "0000ff" };
                        img.mapster('set', true, bp[i].Name, bluemodel);
                    }
                }
            }

            if (!vm.form.model['bodypartsimg' + $scope._selectedQtnIdForBodyParts]) {
                vm.form.model['bodypartsimg' + $scope._selectedQtnIdForBodyParts] = [];

            } else {
                // vm.form.model['bodypartsimg' + $scope._selectedQtnIdForBodyParts] = [];
            }

            if (vm.isCloseBodyPart == 0) {
                global.slideModalShow('#bodyPartsSlider', '.page-header', 'S', { "z-index": "100007" });
                vm.isCloseBodyPart = 1;
            }

        };

        //var showSelectedPart = function (questionId) {
        //     var img = $('.bp_img');
        //    $scope._selectedQtnIdForBodyParts = questionId;
        //    img.mapster('set', false);
        //    var bp = vm.form.model['bodypartsimg' + questionId];
        //    if (bp && bp.length) {
        //        for (var i = 0; i < bp.length; i++) {
        //            if (bp[i].BodyPainTypeName == 'pain' || bp[i].BodyPainTypeName == 'Pain') {
        //                var red = "0000ff";                      
        //                img.mapster('set', true, bp[i].Name, { 'fillColor': red });
        //            }
        //        }
        //    }
        //    if (!vm.form.model['bodypartsimg' + $scope._selectedQtnIdForBodyParts]) {
        //        vm.form.model['bodypartsimg' + $scope._selectedQtnIdForBodyParts] = [];
        //    } else {
        //        // vm.form.model['bodypartsimg' + $scope._selectedQtnIdForBodyParts] = [];
        //    }
        //};

        vm.bodyPartsSliderCloseBtn = function () {
            vm.isCloseBodyPart = 0;
            $('area').mapster('set', false);
            if (vm.form.model['bodypartsimg' + $scope._selectedQtnIdForBodyParts] < 1) {
                var QuesData = global.getMatchedListByProperty(vm.questions, 'QuestionId', $scope._selectedQtnIdForBodyParts);
                var getQuesOptionsIndex = global.getMatchedIndexByObject(QuesData[0].QuestionOption, 'HasBodyParts', 0);
                var getOptionsObj = QuesData[0].QuestionOption[getQuesOptionsIndex];
                vm.form.model['ans' + $scope._selectedQtnIdForBodyParts] = getOptionsObj.QuestionOptionId;
            }

            $scope._selectedQtnIdForBodyParts = 0;
            global.slideModalShow('#bodyPartsSlider', '.page-header', 'S', { "z-index": "100007" });
            $('#bodyPartsSlider.popupSlide').removeAttr('size');
        };

        vm.bodyPartsSliderCompExp = function () {
            global.slideModalMinMax('#bodyPartsSlider', '.page-header', 'S', { "z-index": "100007" });
        };

        vm._bodyPartQuesAnsModl = {
            bodyPartName: '',
            bodyPainTypeId: '',
            bodyPainTypeName: '',
            DisplayName: '',
            severity: 1
        };


        var init_bodyPartQuesAnsModl = function () {
            vm._bodyPartQuesAnsModl = {
                bodyPartName: '',
                bodyPainTypeId: '',
                bodyPainTypeName: '',
                severity: 1
            };
        };



        vm.getBodyTypePainLookup = function () {

            API.get('/CommonLookup/GetGeneralLookupJSON/BODYPAINTYPE', { ShowLoader: true }).then(function (data) {

                $scope.bodyPainType = data.BODYPAINTYPE;
                var htmlBodyType = '<div class="btn-group testHtml" ng-model="vm._bodyPartQuesAnsModl.bodyPainTypeId" bs-radio-group style="border: 1px solid rgb(161, 199, 218); border-radius: 2px;">';

                angular.forEach($scope.bodyPainType, function (item, $index) {

                    htmlBodyType += '<label class="btn btn-default">' + '<input type="radio" class="btn btn-default" value="' + item.Id + '">' + item.Value + '</label>';

                });
                htmlBodyType += '</div>';

                $("#bodyPainTypeId").html("").append(htmlBodyType);
                $compile($("#bodyPainTypeId").contents())($scope);
                vm._bodyPartQuesAnsModl.bodyPainTypeId = $scope.bodyPainType[0].Id;

            });
        };

        var namebishape = '';
        //call from outer scope BodyPartSlider.html
        $scope.OpenbodyPartsQuesAnsSlider = function (e) {

            init_bodyPartQuesAnsModl();
            vm._bodyPartQuesAnsModl.bodyPartName = e.key;
            namebishape = e.key;
            vm._bodyPartQuesAnsModl.DisplayName = global.getMatchedPropertyByProperty(vm.bodyparts, 'LookupName', e.key, 'Value');
            vm.getBodyTypePainLookup();
            global.slideModalShow('#bodyPartsQuesAnsSlider', '.page-header', 'S', { "z-index": "10006" });
        };

        //call from outer scope BodyPartSlider.html
        $scope.removeItemFormPushedArray = function (e) {
            var Index = 0;
            angular.forEach(vm.form.model['bodypartsimg' + $scope._selectedQtnIdForBodyParts], function (item, $index) {
                if (item.Name == e.key) {
                    Index = $index;
                }
            });
            vm.form.model['bodypartsimg' + $scope._selectedQtnIdForBodyParts].splice(Index, 1);
        };


        //   on-click OK
        vm.setBodyParts = function (questionId) {
            //var keys = $('area').mapster('keys', false).split(",");
            //var img = $('#bp_img');
            //var selectedAreas = [];
            //vm.form.model['bodypartsimg' + questionId] = [];
            //// alert(JSON.stringify(keys));
            //if (keys) {
            //    for (var i = 0; i < keys.length; i++) {
            //        if (img.mapster('get', keys[i]) == true) {
            //            selectedAreas.push(keys[i]);
            //            vm.form.model['bodypartsimg' + questionId].push({
            //                Name: keys[i],
            //                Reasons: '',
            //                Severity: 4
            //            });
            //        }
            //    }
            //}        
            //$('area').mapster('set', false);
            // $('#opt' + $scope.currentQuesBodyPart).attr('checked', false);
            // $('#opt' + getOptionsObj.QuestionOptionId).attr('checked', true);

            vm.isCloseBodyPart = 0;

            if (vm.form.model['bodypartsimg' + questionId] < 1) {
                var QuesData = global.getMatchedListByProperty(vm.questions, 'QuestionId', questionId);
                var getQuesOptionsIndex = global.getMatchedIndexByObject(QuesData[0].QuestionOption, 'HasBodyParts', 0);
                var getOptionsObj = QuesData[0].QuestionOption[getQuesOptionsIndex];
                vm.form.model['ans' + questionId] = getOptionsObj.QuestionOptionId;
            }
            global.slideModalShow('#bodyPartsSlider', '.page-header', 'S', { "z-index": "10006" });
        };


        vm.setBodyPartsPushItem = function (questionId) {
            // var selectedAreas = [];
            if (vm._bodyPartQuesAnsModl) {
                vm.form.model['bodypartsimg' + questionId].push({
                    Name: vm._bodyPartQuesAnsModl.bodyPartName,
                    DisplayName: global.getMatchedPropertyByProperty(vm.bodyparts, 'LookupName', vm._bodyPartQuesAnsModl.bodyPartName, 'Value'),
                    BodyPartId: global.getMatchedPropertyByProperty(vm.bodyparts, 'LookupName', vm._bodyPartQuesAnsModl.bodyPartName, 'Id'),
                    BodyPainTypeName: global.getMatchedPropertyByProperty($scope.bodyPainType, 'Id', vm._bodyPartQuesAnsModl.bodyPainTypeId, 'Value'),
                    BodyPainTypeId: vm._bodyPartQuesAnsModl.bodyPainTypeId,
                    Severity: vm._bodyPartQuesAnsModl.severity
                });
            };
            vm.openBodyPartsSlider(questionId);
            global.slideModalShow('#bodyPartsQuesAnsSlider', '.page-header', 'S', { "z-index": "10006" });
        };


        vm.getBodyPartPainseverity = function () {

            // gloimg.mapster('set', true, namebishape, { 'fillColor': '0000ff' });


            vm.isCloseBodyPart = 1;
            vm.setBodyPartsPushItem($scope._selectedQtnIdForBodyParts);
        };

        vm.bodyPartsQuesAnsSliderCloseBtn = function () {

            $scope.isCloseBodyPart = 0;
            global.slideModalShow('#bodyPartsQuesAnsSlider', '.page-header', 'S', { "z-index": "10006" });
            $('#bodyPartsQuesAnsSlider.popupSlide').removeAttr('size');
        };
        vm.bodyPartsQuesAnsSliderCompExp = function () {
            global.slideModalMinMax('#bodyPartsQuesAnsSlider', '.page-header', 'S', { "z-index": "10006" });
        };


        //Coach Execute Survey For Player
        var call = false;
        var callBackFunction = null;
        $scope._getPlayerListSlider = function () {


            $scope.addPlayer.Name = "";
            if (!call) {

                $scope.players_kOptions = getPlayersDataSource();
                call = true;

            } else {

                $scope.searchByPlayerName();

            }
            global.slideModalShow('#showOrgPlayerSlider', '.page-header', 'L');
            $scope._lookupEvents = [];
            $scope._avtivityReportList = [];
            $scope.BasicInfo = [];
        };

        $scope.showOrgPlayerSliderCloseBt = function () {
            global.slideModalShow('#showOrgPlayerSlider', '.page-header', 'L');
            $('#showOrgPlayerSlider.popupSlide').removeAttr('size');
        };

        $scope.showOrgPlayerSliderCompExp = function () {
            global.slideModalMinMax('#showOrgPlayerSlider', '.page-header');
        };

        $scope.searchByPlayerName = function () {
            var grid = $("#playersTemplateGrid").data("kendoGrid");
            grid.dataSource.page(1);
        }

        $scope.getUserDetails = function (item) {

            $scope.selectedPlayerName = item.Name;
            _selectedPlayerUserId = item.UserId;
            getSurveyForm($scope._eventMetaId, $scope._surveyId);
            $scope.showOrgPlayerSliderCloseBt();
            

        };

        //Org Player list
        $scope.addPlayer = {};
        $scope._lookupEvents = [];
        $scope._avtivityReportList = [];
        $scope.BasicInfo = [];

        $scope.selectedPlayerName = "";
        var _selectedPlayerUserId = "";
        var getPlayersDataSource = function () {

            var playersList = {
                dataSource: {
                    schema: {
                        data: function (data) {
                            var dataList = data["PlayersForEventLst"];
                            return dataList || [];
                        },
                        total: function (data) {
                            return data["Pagination"].TotalRecords || 0;
                        }
                    },
                    transport: {
                        read: function (e) {
                            var dir = "";
                            var field = "";
                            if (e.data.sort != undefined && e.data.sort[0] != undefined) {
                                field = e.data.sort[0].field;
                                dir = e.data.sort[0].dir;
                            }
                            var filterOptions = {};
                            filterOptions.SearchText = $scope.addPlayer.Name ? $scope.addPlayer.Name : '';
                            filterOptions.OrganizationId = _orgId;
                            filterOptions.Page = e.data.page,
                                filterOptions.PageSize = e.data.pageSize,
                                filterOptions.Dir = dir,
                                filterOptions.Field = field,
                                filterOptions.ShowAll = false,
                                API.getWithParams('/Scheduler/PlayersForEventGet', filterOptions).then(function (data) {
                                    e.success(data["Data"]);
                                });
                        }
                    },
                    pageSize: 20,
                    serverPaging: true,
                    serverSorting: true
                },
                rowTemplate: kendo.template($("#playerListTemplate").html()),
                sortable: true,
                pageable: {
                    pageSize: 20,
                    pageSizes: [20, 50, 100, 200],
                    refresh: true,
                    messages: {
                        itemsPerPage: ""
                    }
                },
                columns: [{
                    title: "Name",
                    field: "NameWithTeam",
                    width: "50%"
                },
                {
                    title: "Date Of Birth",
                    field: "BirthDate",
                    width: "10%"
                }, {
                    title: "Graduation Year",
                    field: "GraduationYear",
                    width: "12%"
                },
                {
                    title: "Position",
                    field: "PlayerPosition",
                    width: "10%"
                },
                {
                    title: "",
                    field: "",
                    width: "10%"
                }
                ],
            }
            return playersList;
        };

    }]);

})(angular.module('SurveyModule', []));