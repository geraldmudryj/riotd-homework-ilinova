# ДЗ №5. API Reference: DemoQA Book Store

Автор: Ильинова Полина Сергеевна. Базовый URL: `https://demoqa.com`.

## Использованная документация

Источник схем - официальный [Swagger](https://demoqa.com/swagger/) и объект `swaggerDoc` в [swagger-ui-init.js](https://demoqa.com/swagger/swagger-ui-init.js). Каталог: [Books](https://demoqa.com/books); вход: [Login](https://demoqa.com/login); личная коллекция: [Profile](https://demoqa.com/profile).

В примерах `<test-user-id>` и `<token>` обозначают идентификатор пользователя и токен авторизации.

## GET /BookStore/v1/Books

Получает общий каталог книг. Параметры пути, query и тело отсутствуют. Отдельных параметров пагинации и поиска эта операция в Swagger не объявляет.

**Авторизация.** В корне Swagger указаны альтернативы Basic и Bearer для API; у этого метода исключение явно не задано. При фактическом GET без Authorization сервер вернул 200. Для чтения публичного каталога на момент проверки токен не понадобился; формальная спецификация и наблюдаемое поведение расходятся.

### HTTP-запрос

```http
GET /BookStore/v1/Books HTTP/1.1
Host: demoqa.com
Accept: application/json
```

### Успешный ответ

`200 OK`. Ниже валидный сокращённый пример: оставлена одна книга и только описываемые поля из реально полученного ответа. Полный каталог содержит дополнительные книги и поля.

```json
{
  "books": [
    {
      "isbn": "9781449325862",
      "title": "Git Pocket Guide",
      "author": "Richard E. Silverman",
      "publisher": "O'Reilly Media",
      "pages": 234
    }
  ]
}
```

### Параметры и поля ответа

| Поле | Тип по Swagger | Обязательность | Назначение |
|---|---|---|---|
| Параметры запроса | Отсутствуют | Не применимо | Возвращается каталог целиком |
| books | array of BookModal | Не отмечена в required; есть в наблюдавшемся ответе | Книги каталога |
| books[].isbn | string | Не отмечена в required | Идентификатор издания; строка сохраняет ведущие нули |
| books[].title | string | Не отмечена в required | Название |
| books[].author | string | Не отмечена в required | Автор |
| books[].publisher | string | Не отмечена в required | Издатель |
| books[].pages | number | Не отмечена в required | Число страниц; пример 234 |

## POST /BookStore/v1/Books

Добавляет одно или несколько изданий по ISBN в коллекцию указанного пользователя. Перед запросом пользователь должен существовать, иметь право изменять эту коллекцию и пройти штатную авторизацию. Токен получают отдельным `POST /Account/v1/GenerateToken`; `POST /Account/v1/Authorized` лишь проверяет авторизацию и возвращает boolean при успехе.

**Авторизация.** Использовать `Authorization: Bearer <token>` с действительным токеном тестового пользователя. Корневой Swagger также перечисляет Basic как альтернативу; приведённый сценарий использует Bearer, как требует задание. Отсутствие действительной авторизации соответствует документированному 401.

### Тело и заголовки

| Поле | Тип | Обязательность | Назначение |
|---|---|---|---|
| Authorization | string, header | Требуется для защищённой операции | `Bearer <token>` |
| Content-Type | string, header | Для этого JSON-запроса | `application/json` |
| addListOfBooks | object, body | Да: required=true у body-параметра | Тело запроса, имя не оборачивает JSON |
| userId | string | Не отмечено в required модели; необходимо для целевого сценария | Владелец изменяемой коллекции |
| collectionOfIsbns | array of CollectionOfIsbn | Не отмечено в required модели; необходимо для целевого сценария | Список добавляемых изданий |
| collectionOfIsbns[].isbn | string | Не отмечено в required модели; необходимо для целевого сценария | ISBN существующей книги |

В Swagger обязательность body указана через `required=true`; обязательность отдельных полей в моделях не задана.

### HTTP-запрос

```http
POST /BookStore/v1/Books HTTP/1.1
Host: demoqa.com
Authorization: Bearer <token>
Content-Type: application/json
Accept: application/json

{
  "userId": "<test-user-id>",
  "collectionOfIsbns": [
    { "isbn": "9781449325862" }
  ]
}
```

### Успешный ответ

`201 Created`. Swagger одновременно задаёт `type: array` и `$ref: #/definitions/CollectionOfIsbn`, где ссылка указывает на объект с полем isbn. Это неоднозначная схема. Ниже **иллюстративный пример массива по объявленному type**, а не перехваченный ответ сервера.

```json
[
  { "isbn": "9781449325862" }
]
```

| Поле успешной модели | Тип | Обязательность | Назначение |
|---|---|---|---|
| CollectionOfIsbn.isbn | string | Не отмечена в required | ISBN добавленного издания |
| Внешняя структура 201 | Неоднозначна: array вместе с $ref на object | Требует уточнения | Обёртка/список результата |

## Ошибки и действия клиента

| Код | GET Books: объявлен? | POST Books: объявлен? | Возможная причина | Действия клиента |
|---|---|---|---|---|
| 400 Bad Request | Нет, в разделе responses только 200 | Да | Некорректное тело/данные; конкретные варианты требуют проверки | Проверить JSON, типы, userId и ISBN. Исправить запрос; не повторять неизменённый автоматически |
| 401 Unauthorized | Нет | Да | Нет необходимой авторизации, токен недействителен или просрочен | Повторно авторизоваться штатным способом и получить действительный токен; не записывать его в журнал |

Для POST обе ошибки ссылаются на `MessageModal`: `code` типа **number**, `message` типа **string**; required и конкретные значения в модели не заданы. Схематический JSON, не реальный ответ и не фиксированное соответствие HTTP-коду:

```json
{ "code": 0, "message": "Пояснение ошибки от сервера" }
```

Клиент сначала проверяет HTTP-статус, затем поля `code` и `message`. В Swagger коды 400 и 401 указаны для POST; для GET указан только 200.

Ссылки на операции в Swagger: [GET Books](https://demoqa.com/swagger/#/BookStore/BookStoreV1BooksGet), [POST Books](https://demoqa.com/swagger/#/BookStore/BookStoreV1BooksPost).
